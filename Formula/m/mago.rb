class Mago < Formula
  desc "Toolchain for PHP to help developers write better code"
  homepage "https://github.com/carthage-software/mago"
  url "https://github.com/carthage-software/mago/releases/download/1.72.1/source-code.tar.gz"
  sha256 "0ba112d46194981d38212e2b5397cc641877f881618d520c7846e9204e8f28b2"
  license any_of: ["Apache-2.0", "MIT"]

  bottle do
    manifest_sha256 "28722f677bebf7612ef896ef4c2c908fbe19ec82bd5e08dc63a5abb86368886c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6cc70c4e049529d0e2c36d1e056decbd15083a9cc66f039b1596ba42d6c9bb34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6953caf47e0cbd78df37cf0c0fd43a5a6c78a9324c0ab400dd40a6f5dc46ba1f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2972019c6bb9167a9243c7d48bf1ddea6ed16b0e6212489c056524ec5a11cf32"
    sha256 cellar: :any,                 arm64_linux:       "7515db0e640d880bb493a44debcab06775bd32e92ab6a501d7bbd80022e07388"
    sha256 cellar: :any,                 x86_64_linux:      "e7a7b18df5ea688c0173cc4f57c61dd2f8ba43074b54a1e76d93aa8f1d1955f3"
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
