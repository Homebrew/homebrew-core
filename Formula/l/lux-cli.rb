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
    manifest_sha256 "f5fe230b9f71cf34087dc2f886cadb391e54fee78298ddb09ab35f76c3cda39f"
    sha256 cellar: :any, arm64_golden_gate: "bf12510f71c1f91029bfd446cf3c785feae6761d729d71a99be040cae4a1dabb"
    sha256 cellar: :any, arm64_tahoe:       "d91b8b1d10f20d88ac11a3bfce3dd7901e84de931869b6ead3b57b69b28bbef2"
    sha256 cellar: :any, arm64_sequoia:     "573e187f99d61ace81aca8d426b4161c35b25c4ef66042f6540d142134984910"
    sha256 cellar: :any, arm64_linux:       "f66aedaa633b55fb05db83e4968481c94a9ef74ec844b31964154ba12dbca2a5"
    sha256 cellar: :any, x86_64_linux:      "5b59d8e5be5ef55a4f71492d9800abb1515c1c0ccde2b13953c6602d8d35c030"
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
