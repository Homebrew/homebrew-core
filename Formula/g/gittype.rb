class Gittype < Formula
  desc "CLI code-typing game that turns your source code into typing challenges"
  homepage "https://github.com/unhappychoice/gittype"
  url "https://github.com/unhappychoice/gittype/archive/refs/tags/v0.10.5.tar.gz"
  sha256 "2b9930fd295842ab753e56fe39a544cb2fbc00afe631b749795960b8ad6d888e"
  license "MIT"
  revision 1
  head "https://github.com/unhappychoice/gittype.git", branch: "main"

  bottle do
    manifest_sha256 "4a454591e9d9d106dd0b61236e22af3309fc571e5beb713b0152a8d790179757"
    sha256 cellar: :any, arm64_golden_gate: "dd640f33b217b3a60253ee39c2ffa06462a1d09017b054695b0420ac10a3a87f"
    sha256 cellar: :any, arm64_tahoe:       "ce7fd6ae77f4bf046233a51a137cb360d8d4664414686fceab02e3e6d08d6dda"
    sha256 cellar: :any, arm64_sequoia:     "227aea7b31e95ab1c3824f47d05fea268aa2da1c14952a9b9855c6bcc7ce21aa"
    sha256 cellar: :any, arm64_linux:       "a280a9877bc1be948a53a3f33198c8fb0282905a0ec9c0135bd84129755fda04"
    sha256 cellar: :any, x86_64_linux:      "f21d006de2bedbfeb23fa2cd368a79eeb6c7b1931431da4bf5c4e73f0ee0a012"
  end

  depends_on "openssl@4" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/unhappychoice/gittype/pull/564

  uses_from_macos "sqlite"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Work around `shaku` modules hanging Rust 1.99+: https://github.com/rust-lang/rust/issues/164727
  # Remove the resources and the `database.rs` patch when fixed in Rust or `shaku`.
  resource "shaku" do
    url "https://static.crates.io/crates/shaku/shaku-0.6.3.crate"
    sha256 "5a53439ced3494971c8fd8c314cc526adbf6b924cfa0906e996752f13e36a65c"

    patch do
      file "Patches/gittype/shaku.patch"
      type :unofficial
      resolves "https://github.com/rust-lang/rust/issues/164727"
    end
  end

  resource "shaku_derive" do
    url "https://static.crates.io/crates/shaku_derive/shaku_derive-0.6.1.crate"
    sha256 "524f791f1f958b9c1825c1e48657d3bc485ee9ac4a1c7c226ab7fc7010afa7dc"

    patch do
      file "Patches/gittype/shaku_derive.patch"
      type :unofficial
      resolves "https://github.com/rust-lang/rust/issues/164727"
    end
  end

  # `cargo update --precise 0.9.114 openssl-sys` for minimum needed to use OpenSSL 4
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    patched_crates = resources.flat_map do |r|
      path = buildpath/r.name
      r.stage(path)
      ["--config", "patch.crates-io.#{r.name}.path=\"#{path}\""]
    end
    system "cargo", "install", *patched_crates, *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gittype --version")

    %w[history stats export].each do |cmd|
      output = shell_output("#{bin}/gittype #{cmd} 2>&1", 1)
      assert_match "command is not yet implemented", output
    end

    output = shell_output("#{bin}/gittype repo list 2>&1", 1)
    assert_match "Error: Terminal error: Not running in a terminal environment", output
  end
end

__END__
diff --git a/src/infrastructure/database/database.rs b/src/infrastructure/database/database.rs
--- a/src/infrastructure/database/database.rs
+++ b/src/infrastructure/database/database.rs
@@ -20,6 +20,10 @@ pub struct Database {
     connection: Mutex<Connection>,
 }
 
+impl<M> shaku::ComponentInterface<M> for Database {
+    type Interface = dyn DatabaseInterface;
+}
+
 impl shaku::Component<crate::presentation::di::AppModule> for Database {
     type Interface = dyn DatabaseInterface;
     type Parameters = ();
diff --git a/Cargo.lock b/Cargo.lock
index 692a8d3..358932b 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -2173,9 +2173,9 @@ dependencies = [
 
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
