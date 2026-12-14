class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.66.3/source-code.tar.gz"
  sha256 "9ecd3a250b3e19f4087ec913267486a6cf657dc45a96edd8b26c128c94f626b1"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "f4206d6cc4e79bde8e983ee167a69ee05a3b5c3cbaac50e2125645c44a82c22d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e9536998b5d5507093c50ea7d247ed09ab8f2f23651e531dfed5cbb8ec6740a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "396b384b5c79336d977b61fd53c445f6d9c107ab161df1face024d71fdfc3d22"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "11dada9d33b222281ac2ea6ce369fef63e327f769b14fdf519f9eb88539ff362"
    sha256 cellar: :any,                 arm64_linux:       "331a99c06e7912ba7c4d5eba7e8db30d5553db9387f53858f75007bebce4df67"
    sha256 cellar: :any,                 x86_64_linux:      "8388eace8d1ede9ca53639e03e778a175eb26dc382935b685b061314608b33d2"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mago --version")

    (testpath/"example.php").write("<?php echo 'Hello, Mago!';")
    output = shell_output("#{bin}/mago lint . 2>&1")
    assert_match "Missing `declare(strict_types=1);` statement at the beginning of the file", output

    (testpath/"unformatted.php").write("<?php echo 'Unformatted';?>")
    system bin/"mago", "fmt"
    assert_match "<?php echo 'Unformatted';?>", (testpath/"unformatted.php").read
  end
end
