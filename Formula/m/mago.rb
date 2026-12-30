class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.74.1/source-code.tar.gz"
  sha256 "faeac97e67c4e806f8c8388a474ba4ddb8b6484f6c6c0b5d97ea9b8a341b5c3a"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "ee6687d7e30235466ec504b0b58fe5b431d1b1315b82cad8b8e2c3fc0117958e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ce8fb3b1938f6f568b22e21cc9c194a972e976323bbf907a2865470a79a4bdf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "84bf7323ee43876ff4db5cfdc7264059aa5510c37025aa75ca108f16829dcd9f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "761636672f8729dbe22929c236eeb63ae66f602325693e26e5eeeeff949595cb"
    sha256 cellar: :any,                 arm64_linux:       "c3b0f140a6c2c968ca5de1ddf0061c2839128264773c0951026b8863044ddfeb"
    sha256 cellar: :any,                 x86_64_linux:      "7a202097c74d268fcf89d7b04004eccd70fa36c1e5010e385546ab16319ef2ba"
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
