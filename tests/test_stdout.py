import pathlib
import subprocess
import sys
import tempfile
import unittest


SASSC = pathlib.Path(sys.argv.pop(1)).resolve() if len(sys.argv) > 1 else None


class StdoutTest(unittest.TestCase):
    def test_stdout_matches_output_file(self):
        source = 'a { content: "caf\u00e9"; color: red; }\nb { width: 1px; }\n'.encode('utf-8')
        with tempfile.TemporaryDirectory() as directory:
            input_path = pathlib.Path(directory) / 'input.scss'
            output_path = pathlib.Path(directory) / 'output.css'
            redirected_path = pathlib.Path(directory) / 'redirected.css'
            input_path.write_bytes(source)
            for style in ('expanded', 'compressed'):
                with self.subTest(style=style):
                    args = [str(SASSC), '--quiet', '--style=' + style, str(input_path)]
                    stdout = subprocess.run(args, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE).stdout
                    subprocess.run(args + [str(output_path)], check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                    with redirected_path.open('wb') as redirected:
                        subprocess.run(args, check=True, stdout=redirected, stderr=subprocess.PIPE)
                    self.assertEqual(stdout, output_path.read_bytes())
                    self.assertEqual(stdout, redirected_path.read_bytes())
                    self.assertNotIn(b'\r\n', stdout)
                    self.assertIn('caf\u00e9'.encode('utf-8'), stdout)
                    self.assertIn(b'\n', stdout)

    def test_stdin_stdout_uses_lf(self):
        result = subprocess.run(
            [str(SASSC), '--style=expanded', '--'],
            input=b'a { color: red; }\n', check=True,
            stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        )
        self.assertEqual(result.stdout, b'a {\n  color: red;\n}\n')


if __name__ == '__main__':
    if SASSC is None:
        sys.exit('Usage: python tests/test_stdout.py PATH_TO_SASSC')
    unittest.main()
