class LuxCli < Formula
  desc "Luxurious package manager for Lua and Luau"
  homepage "https://lux.lumen-labs.org"
  url "https://github.com/lumen-oss/lux/archive/refs/tags/v0.55.7.tar.gz"
  sha256 "e2e66886cf7bc6a2f657f4436d85d92f440b1930c34a771b93852df0cee2620b"
  license "LGPL-3.0-or-later"
  head "https://github.com/lumen-oss/lux.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "b802eb3fbd349fec96b1d0bb9de3657406d437e79a92bcced0badf3cd593084d"
    sha256 cellar: :any, arm64_golden_gate: "70bfd02b3cbec4a46bfcb4b2538651bc2c20094dd0e0e3112268d83406eb3b97"
    sha256 cellar: :any, arm64_tahoe:       "1c643a9cc96b1493a585b91bc968c59c880e3657b6e7c8ce1df809c87099dd58"
    sha256 cellar: :any, arm64_sequoia:     "831c187ae943ea825b471a54dddbb5759797a18956c130b610abdd04af192997"
    sha256 cellar: :any, arm64_linux:       "640abdd016afe74cbd12a1741c46400ca62aa1fa271a74267b3f90e0c2f4ded7"
    sha256 cellar: :any, x86_64_linux:      "75b47e1da136a40f97db420daa7674c628c393a3d7930448922b4ee499e85522"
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
