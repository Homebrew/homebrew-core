class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.72.3/source-code.tar.gz"
  sha256 "39342b37dab50735bb6b2f35883c44a171476169fec7acab9a65cd665befc1be"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "d9814dd36e0f3038393416a8101e91710b185b96572be75ccee9895ddaec29b2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18837a3dbf9bd00d2004e864e0eeda5c5b4a65c4adcbab7e198d8841365e47ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50391ac43b445d2b8190faa1136f43d6d2cf947f61f2d68a6b703d4b7515f8e9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5e91ed9bf0e5b90f52362a3001702ba7b2090d9f04712071b90e7e2c2a28c48c"
    sha256 cellar: :any,                 arm64_linux:       "5f42293d14c095179d9fb30af2dd1a061caea5ca81afdc44894a3a0c0fc0ec85"
    sha256 cellar: :any,                 x86_64_linux:      "22747617a04335e1441545222189acdb35d24eaa61643477a5e10460927c7331"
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
