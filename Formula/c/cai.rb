class Cai < Formula
  desc "CLI tool for prompting LLMs"
  homepage "https://github.com/ad-si/cai"
  url "https://github.com/ad-si/cai/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "671ccd2bf0c0c8726a36e30861da06a77fd727102ea1bec3faa7c8b14ce3cb4f"
  license "ISC"
  head "https://github.com/ad-si/cai.git", branch: "main"

  bottle do
    manifest_sha256 "208aa8d1970f49c20ee8851f9664681a9535de89844df2d3bce2bdd442147f94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d10fb8b3b26260a29b78e1e528192373f7ae28e781126da74fda558f08baee0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ae1f8884cf3b6a63b6613a39963e5011d7b467d88d9f2d0f4f473bfe2ac5e32e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7b7de71aa45eb68cde34206734d91bf55e24caa0d6a426cd241cb23b85d6591c"
    sha256 cellar: :any,                 arm64_linux:       "01108a12c6d3b14c93a384bb9b6745544b23f1afe9492798f4920e9bcb3c5146"
    sha256 cellar: :any,                 x86_64_linux:      "c85a3e03127f6591174d1ecd393a6b9691bb7a3c7392c8cd928decb3ab2f4e9e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite"

  on_linux do
    depends_on "openssl@4"
    depends_on "zlib-ng-compat"
  end

  # Update to openssl 0.10.78 and openssl-sys 0.9.114 for minimum needed to use OpenSSL 4
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    output = shell_output("#{bin}/cai anthropic claude-opus Which year did the Titanic sink 2>&1", 1)
    assert_match "An API key must be provided", output

    output = shell_output("#{bin}/cai ollama llama3 Which year did the Titanic sink 2>&1", 1)
    assert_match "error sending request for url", output
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index 528e8f2..0f249d0 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1981,9 +1981,9 @@ dependencies = [
 
 [[package]]
 name = "openssl"
-version = "0.10.68"
+version = "0.10.78"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "6174bc48f102d208783c2c84bf931bb75927a617866870de8a4ea85597f871f5"
+checksum = "f38c4372413cdaaf3cc79dd92d29d7d9f5ab09b51b10dded508fb90bb70b9222"
 dependencies = [
  "bitflags 2.11.1",
  "cfg-if",
@@ -2013,9 +2013,9 @@ checksum = "ff011a302c396a5197692431fc1948019154afc178baf7d8e37367442a4601cf"
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.104"
+version = "0.9.114"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "45abf306cbf99debc8195b66b7346498d7b10c210de50418b5ccd7ceba08c741"
+checksum = "13ce1245cd07fcc4cfdb438f7507b0c7e4f3849a69fd84d52374c66d83741bb6"
 dependencies = [
  "cc",
  "libc",
