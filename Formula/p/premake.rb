class Premake < Formula
  desc "Write once, build anywhere Lua-based build system"
  homepage "https://premake.github.io/"
  url "https://github.com/premake/premake-core/archive/refs/tags/v5.0.0.tar.gz"
  sha256 "ed52d17463112d6b93bc6e34bb6e15c6332e1f313ad5259fdde60e270aa30aec"
  license "BSD-3-Clause"
  version_scheme 1
  head "https://github.com/premake/premake-core.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "417e109266ad56b0fc9da894a2ee8be619e40284e88b890e7a62890f33703f55"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "788618e906dabd22edd001b9b07d59d578cc89bf76e7b54c8691a84de030ef8c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "42378504eb63f6a1c7661e88ce2e85c5c8f426f30642babfd4bea6d1fb2ea7c8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f289497e3e783cf88a420d6ba28bb349502dec472dae2dc331fc5a05d22337db"
    sha256 cellar: :any,                 arm64_linux:       "d110409054a8b8f63142eb2668d5b2140598b693bd5e262c5e9e5a1960ea9380"
    sha256 cellar: :any,                 x86_64_linux:      "54813a07a26527567ec10d904b765ca2e588a421cb90eade219d6c799fafeaf8"
  end

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    platform = OS.mac? ? "osx" : "linux"
    system "make", "-f", "Bootstrap.mak", platform
    system "./bin/release/premake5", "gmake"
    system "./bin/release/premake5", "embed"
    system "make"
    bin.install "bin/release/premake5"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/premake5 --version")
  end
end
