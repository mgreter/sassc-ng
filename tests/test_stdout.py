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

    def test_stdin_matches_file_for_binary_input(self):
        plain = '/*! before\u001a after */\r\na { content: "caf\u00e9 \U0001f600"; }\r\n'
        cases = {
            'utf8-control-z': plain.encode('utf-8'),
            'utf16le': b'\xff\xfe' + plain.encode('utf-16le'),
            'utf16be': b'\xfe\xff' + plain.encode('utf-16be'),
            'utf16le-empty': b'\xff\xfe',
            'utf16be-empty': b'\xfe\xff',
        }
        with tempfile.TemporaryDirectory() as directory:
            path = pathlib.Path(directory) / 'input.scss'
            for name, source in cases.items():
                with self.subTest(case=name):
                    path.write_bytes(source)
                    args = [str(SASSC), '--quiet', '--style=expanded']
                    file_result = subprocess.run(args + [str(path)], check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                    stream_result = subprocess.run(args + ['--'], input=source, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                    self.assertEqual(stream_result.stdout, file_result.stdout)
                    with path.open('rb') as redirected:
                        from_file = subprocess.run(args + ['--'], stdin=redirected, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
                    self.assertEqual(from_file.stdout, file_result.stdout)
                    if 'empty' not in name:
                        self.assertIn(b'before\x1a after', stream_result.stdout)
                        self.assertIn('caf\u00e9 \U0001f600'.encode('utf-8'), stream_result.stdout)

    def test_malformed_utf16_is_rejected(self):
        for data in (b'\xff\xfea', b'\xfe\xff\xd8\x00'):
            with self.subTest(data=data):
                result = subprocess.run(
                    [str(SASSC), '--quiet', '--'], input=data,
                    stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                )
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(b'Invalid UTF-8', result.stderr)


if __name__ == '__main__':
    if SASSC is None:
        sys.exit('Usage: python tests/test_stdout.py PATH_TO_SASSC')
    unittest.main()
