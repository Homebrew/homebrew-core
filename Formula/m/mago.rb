class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.73.0/source-code.tar.gz"
  sha256 "84b994195e24a1376ffad8957bd53df525917dba28085350285ce613c7c0e42f"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "b65266d034f531350426ba7221ec8e21f88afe7501f3d2abd6977338fbf1dbc8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2208c9ec688ea3ccfb921e866d3653f97f6003eb1a3ed8940106e1d916238dde"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "edbbef2fd63ba7589efb05355abf3d2861e5a0fa26c3788e990458eb4bdef728"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "378a45e2d485137d0abbf7904bc843d235997d274548d77a27401ade01e40420"
    sha256 cellar: :any,                 arm64_linux:       "24b01d95fd6811ac1bbf1b9b2f6af0472a47272f35d9f84a313569c02fd2e229"
    sha256 cellar: :any,                 x86_64_linux:      "46da5125704bc93cca6a6bfbf2a57af079ff96a694f5d387733996ead766432c"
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
