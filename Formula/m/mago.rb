class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.65.0/source-code.tar.gz"
  sha256 "19f65aaa846e7bed73e46b20427054d400553c9d739cee8731a6784e4dc70bee"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "c1335da1a9fd4d753e6125a67982717fa6e7b8ed5ac9b318ed5e50ca86b3671c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e943f52916606fab2398ac7c345a1248d0c47780242ca08ad6fef5cab90036f1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a7bd8541a6ba5eebd6f75ceb7f19dc979a971caaf3fc7bb9c2228748a8ee7bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "332d7ce4addbd41454dce2a8e7809081285a0c77c6f5b9e45379d07f4e5a671b"
    sha256 cellar: :any,                 arm64_linux:       "f014abe5db1e811fc94a7bee81dfb7fca66b81a43affc401b46ce168816eb333"
    sha256 cellar: :any,                 x86_64_linux:      "2efb87d207d07976ab9a350c465ff1bd3223fc804a5f28825f2fe531de26cc97"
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
