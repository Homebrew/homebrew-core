class Pkgx < Formula
  desc "Standalone binary that can run anything"
  homepage "https://pkgx.sh"
  url "https://github.com/pkgxdev/pkgx/archive/refs/tags/v2.11.2.tar.gz"
  sha256 "46ea0ed27510dd52cb77a457a59cbbc9a360e5ec6db8673ef55cce93a22522d9"
  license "Apache-2.0"
  head "https://github.com/pkgxdev/pkgx.git", branch: "main"

  bottle do
    manifest_sha256 "57ee7008a30efe8a8a85d011a884282e30010b6ab84f0a8ce2b527559271631d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b4332c5d3a6618bbbe9bc46f40f46f3915b3daef3366c5b5bcb51c10ed548b3c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7a40842883116acc12869a8255a088ae8a5ab7c4643ac7237179cba01b3be454"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2b6311177f36e78c8d06c11289d2001f558110db702fb9da75bc4cab086f045"
    sha256 cellar: :any,                 arm64_linux:       "c5587693d2711d3fd5a1833b40aff22d441933671d9f12cdff1df2b8ca1eefa2"
    sha256 cellar: :any,                 x86_64_linux:      "706f4a28decf867dc208b58da791aef7a2909370f6be6e706f3b98e28b77c212"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite"

  on_linux do
    depends_on "openssl@4" => :build
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    system "cargo", "install", *std_cargo_args(path: "crates/cli")
  end

  test do
    (testpath/"main.go").write <<~GO
      package main

      func main() {
        println("Hello world")
      }
    GO
    assert_match "1.23", shell_output("#{bin}/pkgx go@1.23 version")
    assert_match "Hello world", shell_output("#{bin}/pkgx go@1.23 run main.go 2>&1")
  end
end
