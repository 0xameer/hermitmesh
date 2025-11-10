import subprocess
import sys

def generate_and_save_secret(filename="attic_secret.env"):
    """
    Generates an RSA 4096 key, base64 encodes it with no line breaks,
    and saves it to a file in the specified format.
    """
    try:
        # Command 1: openssl genrsa -traditional 4096
        # Capture stdout as bytes
        p1 = subprocess.Popen(["openssl", "genrsa", "-traditional", "4096"], stdout=subprocess.PIPE, stderr=subprocess.PIPE)

        # Command 2: base64 -w0 (use -w 0 for no wrap on Linux/macOS, or adjust for OS differences)
        # Use a file object for input/output and communicate to avoid deadlocks
        p2 = subprocess.Popen(["base64", "-w", "0"], stdin=p1.stdout, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        p1.stdout.close()  # Allow p1 to receive a SIGPIPE if p2 exits

        # Capture the output and potential errors
        stdout, stderr = p2.communicate()

        # Check for errors from openssl
        if p1.returncode != 0 and p1.returncode is not None:
            print(f"OpenSSL error: {stderr.decode()}", file=sys.stderr)
            return

        # Check for errors from base64
        if p2.returncode != 0 and p2.returncode is not None:
            print(f"Base64 error: {stderr.decode()}", file=sys.stderr)
            return

        # Decode the output bytes to a string (usually utf-8 or ascii) and remove trailing newlines
        # The -w 0 option should handle most wrapping issues, but a final strip can be safe.
        encoded_key = stdout.decode('utf-8').strip()

        # Create the file with the specified content format
        file_content = f'ATTIC_SERVER_TOKEN_RS256_SECRET="{encoded_key}"\n'
        with open(filename, 'w') as f:
            f.write(file_content)

        print(f"Successfully generated key and saved to {filename}")

    except FileNotFoundError as e:
        print(f"Error: Command not found. Ensure openssl and base64 are installed and in your PATH. Details: {e}", file=sys.stderr)
    except Exception as e:
        print(f"An error occurred: {e}", file=sys.stderr)

if __name__ == "__main__":
    generate_and_save_secret()
