class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.10.tar.gz"
  sha256 "6636da68d35b8d3b49757c1d63f7371533dbe3d0703e3295c07b06f8f831f435"
  license "LGPL-3.0-or-later"
  revision 1
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f330782b30598c1cee16a99d93f0ce1525f123f49183a00216c1f54388e0f372"
    sha256 cellar: :any, arm64_golden_gate: "27d55de5538f4ba56ac86be7011abb954e75f47de3ff26eae1fc1084d8fc94c4"
    sha256 cellar: :any, arm64_tahoe:       "9fdcd3851d950df5b98cccfef3ae23f526d11ba6669744745ac8cc95d045cd66"
    sha256 cellar: :any, arm64_sequoia:     "6d9ae6256863799c1ec2d87b160227488a1dd732f1ba0162b352d2c981b3bf64"
    sha256 cellar: :any, arm64_linux:       "1d280d5b1eefd20c193c440f22146dbd6b13f12d130fc5673b16cb391865edd3"
    sha256 cellar: :any, x86_64_linux:      "6252e322ea8188d2b674b2aa734b8964ba04ccf0db64c1b0f105419444b3a276"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gpgme"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`
  depends_on "libgpg-error"
  depends_on "libssh2"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Link against Homebrew's libraries instead of the vendored copies.
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    ENV["OPENSSL_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args(path: "lux-cli")

    generate_completions_from_executable(bin/"lx", "util", "completion")
    system bin/"lx", "util", "man", "--target-dir", man1
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/lx --version")

    (testpath/"unformatted.lua").write "local   x   =   {1,2,3}\nreturn x\n"
    system bin/"lx", "fmt", "--path", testpath/"unformatted.lua"
    assert_equal "local x = { 1, 2, 3 }\nreturn x\n", (testpath/"unformatted.lua").read

    require "utils/linkage"
    [
      formula_opt_lib("gpgme")/shared_library("libgpgme"),
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"lx", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
