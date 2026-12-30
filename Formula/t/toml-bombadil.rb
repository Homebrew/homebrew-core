class TomlBombadil < Formula
  desc "Dotfile manager with templating"
  homepage "https://github.com/oknozor/toml-bombadil"
  url "https://github.com/oknozor/toml-bombadil/archive/refs/tags/4.2.0.tar.gz"
  sha256 "b911678642a1229908dfeabbdd7f799354346c0e37f3ac999277655e01b6f229"
  license "MIT"
  revision 1
  head "https://github.com/oknozor/toml-bombadil.git", branch: "main"

  bottle do
    manifest_sha256 "4c9e66c4e395b6cefd1677a1dee60da062a6be20e67b02d9c656b3f1e1d1e359"
    sha256 cellar: :any, arm64_golden_gate: "083bd78cf7217c666cc2e848c5a54007a6f764aa0522b69b9c99612e9e1e5cc0"
    sha256 cellar: :any, arm64_tahoe:       "37a3eda2ebc426bf25680d9b4e0f4b94b3baa188c041be027faf66e3f2f2e162"
    sha256 cellar: :any, arm64_sequoia:     "98f268e95d78e87581764c56d57107221acc389883fe87dd1cbdf5d604f117e6"
    sha256 cellar: :any, arm64_linux:       "5d745ae111d7b0216dc0a0bd98b60d4de54b16a49aafa997f37586fd2d925082"
    sha256 cellar: :any, x86_64_linux:      "0ad96a184d7d96cab50174e4e2828377d2a9c81178bc9c41e945505490606c5c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"
  depends_on "libssh2"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Support libgit2 2.0
  patch do
    url "https://github.com/oknozor/toml-bombadil/commit/d0f9507743e3e2ee3e5e071af523676ed7f8906f.patch?full_index=1"
    sha256 "1f421db615a48040851407e32022f4d3cc18795a3a41a4917a13db49f6238d36"
    type :unofficial
    resolves "https://github.com/oknozor/toml-bombadil/pull/481"
  end

  # Update to openssl-sys 0.9.114 for minimum needed to use OpenSSL 4
  # Issue ref: https://github.com/oknozor/toml-bombadil/issues/480
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"bombadil", "generate-completions")
  end

  test do
    config_dir = if OS.mac?
      testpath/"Library/Application Support"
    else
      testpath/".config"
    end

    (config_dir/"bombadil.toml").write <<~TOML
      dotfiles_dir = "dotfiles"
    TOML

    (testpath/"dotfiles").mkpath

    output = shell_output("#{bin}/bombadil get vars")

    assert_match(/"arch":\s*".+"/, output)
    assert_match(/"os":\s*".+"/, output)
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index 43f1552..b6eee41 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -1817,9 +1817,9 @@ dependencies = [
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.107"
+version = "0.9.114"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "8288979acd84749c744a9014b4382d42b8f7b2592847b5afb2ed29e5d16ede07"
+checksum = "13ce1245cd07fcc4cfdb438f7507b0c7e4f3849a69fd84d52374c66d83741bb6"
 dependencies = [
  "cc",
  "libc",
