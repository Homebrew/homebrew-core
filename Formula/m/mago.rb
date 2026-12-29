class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.74.0/source-code.tar.gz"
  sha256 "faa980f24c37040244dea686230f1cf0177ba202230b2e97768bcf60d48bead9"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "6cd697ced0382e81c040b7afe79fb2142a9cb99dba2bfd084d8e48c97c4a63e6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff28c2cf7ae357ff07fb4f1612ac25ee0197ec1d432494bbe4b10746747c2e23"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35b5d6273ecff388af55c10b41b78cb819da1f19e4bea6023fb7834a327fb828"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "260a7be8eb162dd1f26853482a3139bf547482e562a21ef4d174acdbcb313731"
    sha256 cellar: :any,                 arm64_linux:       "c9e11f091ccc4a7a1ca681133fdc102eb5873cee7f8d5e828a37da514f2e0647"
    sha256 cellar: :any,                 x86_64_linux:      "746b20406c9a33e320263615706e21698472ffbb825b1ebd34278ee190fbf512"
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
