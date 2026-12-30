class Projectable < Formula
  desc "TUI file manager built for projects"
  homepage "https://dzfrias.dev/blog/projectable"
  url "https://github.com/dzfrias/projectable/archive/refs/tags/1.3.2.tar.gz"
  sha256 "8677aa186b50e28ae1addaa9178b65de9e07b3fcd54056fd92464b49c9f71312"
  license "MIT"
  revision 2
  head "https://github.com/dzfrias/projectable.git", branch: "main"

  bottle do
    manifest_sha256 "3425632e426a7a53c8a61d105b05cc274d7e1e2c2209b47f91ab4c0841ac118b"
    sha256 cellar: :any, arm64_golden_gate: "9908bba9d9fbb950770da0be6feb8730379ec12b8ac720b874728e189d5347ad"
    sha256 cellar: :any, arm64_tahoe:       "9d734b2dc056bd5ea9494558cb233c6803778809911c7a3bdbdf3d625135d3e8"
    sha256 cellar: :any, arm64_sequoia:     "ce18ceb088be65ea6f06b19cd7bcc3ef5b1f8cbafdcec587f188556bfafc0828"
    sha256 cellar: :any, arm64_linux:       "27f846646154b1849736159df34983ca65b96d08f0a028bdc65f8e6f12bdccf0"
    sha256 cellar: :any, x86_64_linux:      "e1985e0f80f8649186099cf80b5b494c43a387d087f37dceb2caf0366445d4ba"
  end

  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Support libgit2 2.0
  patch do
    url "https://github.com/dzfrias/projectable/commit/25c12df5d63f32e315b17973abdd6ee3be05c9c0.patch?full_index=1"
    sha256 "31d8dfe79a04f8dfdd35a62246bf538f695d80820a7cd0ac88ccbeb850cd5fcc"
    type :unofficial
    resolves "https://github.com/dzfrias/projectable/pull/37"
  end

  # `cargo update --precise 0.9.114 openssl-sys` for minimum needed to use OpenSSL 4
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    system bin/"prj", "--version"

    begin
      output_log = testpath/"output.log"
      pid = if OS.mac?
        spawn bin/"prj", testpath, [:out, :err] => output_log.to_s
      else
        require "pty"
        PTY.spawn("#{bin}/prj #{testpath} > #{output_log}").last
      end
      sleep 1
      assert_match "output.log", output_log.read
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end

    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"prj", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index a02e66d..d33692c 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1394,9 +1394,9 @@ dependencies = [
 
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
