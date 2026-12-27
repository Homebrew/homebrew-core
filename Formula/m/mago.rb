class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.71.0/source-code.tar.gz"
  sha256 "3126f8e43ea345c6862c5fce1bda15ac2de32bc26c5ed0e4eff49be91fead71a"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "0c7ae602e228778a2620fecea2c067713562f08739a24dd19b57dece6494373b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5fa3fc1d96ac0e656ac993b2def761eaa29399b4ae1fc3ed8345dfba35a86c66"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "983d878d99aed751c41978a3883274bd64dac63d5034428f4cc07e5a1389fcf8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d40c140345f1fa59a0419d431b739da1a75ea2f7191dad108b8404a96085b875"
    sha256 cellar: :any,                 arm64_linux:       "57e6369c0f3ddcc424d5ee13e9c7d0423ce832b0abfbf8f24ad2297fb17f52a5"
    sha256 cellar: :any,                 x86_64_linux:      "ba98a8f9ef68563791911af824fdc05b33ecd2bc725ba51adaca69e88b163cce"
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
