class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.6.tar.gz"
  sha256 "0e25e2bd18bd6fd12c8af210574f5a01a16b7901b07132bde987da01efe4296b"
  license "LGPL-3.0-or-later"
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8bfed819700d6e5e3a7f21523d1faed6d50760f0e56d48dd773bf29febdbc363"
    sha256 cellar: :any, arm64_golden_gate: "a3ca44d839726b95709551b699953eee5c347e388f8482e455e1607067570f13"
    sha256 cellar: :any, arm64_tahoe:       "d0885dbf8aa5f6c845c4d6d84cd076f66b1529c69c68c308028cfef8d6c1c95b"
    sha256 cellar: :any, arm64_sequoia:     "89f72c512345b233474abf91486c97b5d00213f9a8f30d192fa8cb9663667de7"
    sha256 cellar: :any, arm64_linux:       "2055d5d20fe1932d4e1609b61be25518a13a29b11d559f0a238d588d5900a959"
    sha256 cellar: :any, x86_64_linux:      "632085a1e3c1af45ef1b05f4d10c38838e574a748f3c68d21f91ccf74483a28f"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "gpgme"
  depends_on "libgit2"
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
      formula_opt_lib("libgit2")/shared_library("libgit2"),
      formula_opt_lib("gpgme")/shared_library("libgpgme"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"lx", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
