class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.63.2/source-code.tar.gz"
  sha256 "3a27ddd9510213ea0a2cc30118ae0fd50c0358909cf6c7c803dba63be61c4cfc"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "2b32715d5f87f3c36ff1d5edda4da043253b7902a5c1686a9e64c571286c9afa"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8600545224e1c19f8a584761446d3497c0d538b666d95d5e958c077e2f1ad887"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "38c60b6bdc7ffde78c5795c530b1469071a01a7854d0c901c1816a948cd5371e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e29320a88389c8d04d7b00b2211521b6453c8f4259846e669889c58873257296"
    sha256 cellar: :any,                 arm64_linux:       "39a9c9845a2ede5f0f1f37cb3f5773024f45f6fb78d57d987c40613db95d355a"
    sha256 cellar: :any,                 x86_64_linux:      "df5fbe7b80fb59e605d738471e2d54081df9838be60b24763512e49b287e9236"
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
