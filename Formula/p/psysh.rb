class Psysh < Formula
  desc "Runtime developer console, interactive debugger and REPL for PHP"
  homepage "https://psysh.org/"
  url "https://github.com/bobthecow/psysh/releases/download/v0.12.24/psysh-v0.12.24.tar.gz"
  sha256 "08693e019d30e30a22bb2a911186527d11d6070b2f7a5962be677b9d7ecfc1a1"
  license "MIT"

  bottle do
    manifest_sha256 "f7d845231dcf7c98e29bc4a89da260adde6697ec147dee9f50e63e92b206d9ac"
    sha256 cellar: :any_skip_relocation, all: "39489733b8bdccbd19677f003e46c578457ab3700c10aa5af259c0ffa531c765"
  end

  depends_on "php"

  deny_network_access!

  def install
    bin.install "psysh"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/psysh --version")

    (testpath/"src/hello.php").write <<~PHP
      <?php echo 'hello brew';
    PHP

    assert_match "hello brew", shell_output("#{bin}/psysh -n src/hello.php")
  end
end
