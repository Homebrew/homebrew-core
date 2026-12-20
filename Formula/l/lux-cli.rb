class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.12.tar.gz"
  sha256 "c8e5b2a0d053b2ab9d94db6755aaa037fff787cf6dd880d2c2f35c69753cd778"
  license "LGPL-3.0-or-later"
  revision 1
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bcb1ed2dcf9dd3b93461386dc1ca285af348c6f87167162e54bc6aabbc940ee6"
    sha256 cellar: :any, arm64_golden_gate: "f014d70fb45b82c1573b76714c098885a2536a62e01dcbcdc764f60645f27843"
    sha256 cellar: :any, arm64_tahoe:       "38bd6cf85325e86a0389c58737c25a9bf1f573b142dad208df2d84ec8f52b61a"
    sha256 cellar: :any, arm64_sequoia:     "c1e59c7cd597a6920bcf79d8558dcee6ef7db57236ddfd10b10937e253a8f0ae"
    sha256 cellar: :any, arm64_linux:       "22a49f60d209db0d192e324b8d78e222246d4158f3c369c88edab66569f3223c"
    sha256 cellar: :any, x86_64_linux:      "a1d72b63214699066de75eddd32abd710247eace8aa81f5169ba44a169d821d1"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gpgme"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/lumen-oss/lux/issues/2350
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
