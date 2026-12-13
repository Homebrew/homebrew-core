class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.66.2/source-code.tar.gz"
  sha256 "acaf505e05e3c668e1f74b2e4b07b3555340eccd34fc666343dacee8eb34b717"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "dc130801dafc2ae49d68e314597edd5c728542384c9b920e7b2f14288ad1640a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ba7a6303a2b5ac0f13da548b1d5e15526d8a35e9a9128fe40911bb493027ae0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "33c260d27bffbca1e8596b834262c1650d1a1e9ac2a886971578e8c2edcd705a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "489f4ec524835d93440eefe138f9dabd7ec39d0e1cc992d4442eb9b19b6b3391"
    sha256 cellar: :any,                 arm64_linux:       "08b116bf830e45ed17d8bcbf9d4c3e66a220b3023ece80a223df020d16e1116b"
    sha256 cellar: :any,                 x86_64_linux:      "65cd03e106a2acbba51e26a408f9386ac1d9ed1f78f253b6c3809d478446fbfe"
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
