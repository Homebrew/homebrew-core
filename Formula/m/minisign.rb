class Minisign < Formula
  desc "Sign files & verify signatures. Works with signify in OpenBSD"
  homepage "https://jedisct1.github.io/minisign/"
  url "https://github.com/jedisct1/minisign/archive/refs/tags/2.0.0.tar.gz"
  sha256 "32d44d4b093a10ee428e2fe2180e01368cb4cf23e287651c2995ecc12706cdfb"
  license "ISC"

  bottle do
    manifest_sha256 "69eaa628277e83f00b8c9e4ff1b14d206e0fbe3bee78869b7e138725d6ead2e2"
    sha256 cellar: :any, arm64_golden_gate: "ae0059dd5412ab815f7e5b2e677c97079789644831cee0e246d5ffd88caba1bb"
    sha256 cellar: :any, arm64_tahoe:       "f7c921833b4dc1500413728c9e595ab9329b2ecdd54eca2cf081c4ee3cb9fab6"
    sha256 cellar: :any, arm64_sequoia:     "150176c235b7da8d7346867320e3d0e09c0e2deb3c2575bd7baa4dd458969a03"
    sha256 cellar: :any, arm64_linux:       "fb79f521c3ff540a289c39cf51814943fa2e68139cc1bf7060e8b8b09b94e337"
    sha256 cellar: :any, x86_64_linux:      "861966d0e80b14126140bdb8c40988d09a071a029100cb9fb0ceeda41e5c79a1"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "libsodium"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    require "expect"
    require "pty"

    (testpath/"homebrew.txt").write "Hello World!"
    timeout = 5

    PTY.spawn(bin/"minisign", "-G") do |r, w, pid|
      refute_nil r.expect("Password: ", timeout), "Expected password input"
      w.write "Homebrew\n"
      refute_nil r.expect("Password (one more time): ", timeout), "Expected password confirmation input"
      w.write "Homebrew\n"
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      r.close
      w.close
      Process.wait(pid)
    end
    assert_path_exists testpath/"minisign2.pub"

    PTY.spawn(bin/"minisign", "-Sm", "homebrew.txt") do |r, w, pid|
      refute_nil r.expect("Password (#{testpath}/.minisign/minisign2.key)", timeout), "Expected password input"
      w.write "Homebrew\n"
      r.read
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      r.close
      w.close
      Process.wait(pid)
    end
    assert_path_exists testpath/"homebrew.txt.minisig2"
  end
end
