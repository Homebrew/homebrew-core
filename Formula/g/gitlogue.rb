class Gitlogue < Formula
  desc "Cinematic Git commit replay tool"
  homepage "https://github.com/unhappychoice/gitlogue"
  url "https://github.com/unhappychoice/gitlogue/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "a2376359c8fa878da94b273513fad649085ce3c4a4d4efd61acb124530172e7e"
  license "ISC"
  revision 1
  head "https://github.com/unhappychoice/gitlogue.git", branch: "main"

  bottle do
    manifest_sha256 "7b69397288eb2037de57afe0f80b80054521da194e18b4d0f92f8a4e34be3470"
    sha256 cellar: :any, arm64_golden_gate: "03498ebd4592582905a3707d494ece9602cebbae611a9f219da42b277129ecb8"
    sha256 cellar: :any, arm64_tahoe:       "f0865ba1170aa48640fdd9e1c205d6c7e9ee4e8e561974e6a92f28098254689a"
    sha256 cellar: :any, arm64_sequoia:     "3759592e95ac2446071f7b27349e441a8ed86a9e48327ea87c5bd08e7af9e832"
    sha256 cellar: :any, arm64_linux:       "9d7f4fe69978898dd3df44366414217f0b44a359098af1888c33b2c310229fde"
    sha256 cellar: :any, x86_64_linux:      "20e447e6dd7daef69c5ea6ec4877964016e9a869bc19a44688477f9ed2b691fe"
  end

  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/unhappychoice/gitlogue/pull/280

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Update to openssl-sys 0.9.114 for minimum needed to use OpenSSL 4
  # Issue ref: https://github.com/unhappychoice/gitlogue/issues/226
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gitlogue --version")

    assert_match "Error: Not a Git repository", shell_output("#{bin}/gitlogue 2>&1", 1)
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index 698ae5b..ce63719 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1197,9 +1197,9 @@ dependencies = [
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.111"
+version = "0.9.114"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "82cab2d520aa75e3c58898289429321eb788c3106963d0dc886ec7a5f4adc321"
+checksum = "13ce1245cd07fcc4cfdb438f7507b0c7e4f3849a69fd84d52374c66d83741bb6"
 dependencies = [
  "cc",
  "libc",
