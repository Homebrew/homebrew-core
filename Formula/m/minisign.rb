class Minisign < Formula
  desc "Sign files & verify signatures. Works with signify in OpenBSD"
  homepage "https://jedisct1.github.io/minisign/"
  url "https://github.com/jedisct1/minisign/archive/refs/tags/2.0.1.tar.gz"
  sha256 "7e3667e239d991f4741e2ad5471e789007fdd76bc753a20e9147c942ff47a6fb"
  license "ISC"

  bottle do
    manifest_sha256 "35d0d31af74f8592789ee79998aedf8270cb68ea132f6ee46a623a5961661f06"
    sha256 cellar: :any, arm64_golden_gate: "b1d3ea6773e0ac137d269df8f64949474d75187df488e6e256e57c5066099c9e"
    sha256 cellar: :any, arm64_tahoe:       "a7bc4c2241d371ed329244d7352cdbb088deca65447f5925b0cd77b9198141b7"
    sha256 cellar: :any, arm64_sequoia:     "c137449c44b1db1b108cbd4830d7c9cc3f5470ba7e8b39f8daf8efdcf0299f65"
    sha256 cellar: :any, arm64_linux:       "c274d4c8dd9d27ab90fa49e948227089ba58bcd261b80cb3b914789840f5cc47"
    sha256 cellar: :any, x86_64_linux:      "e68007923eeaf0cac4a5d7054c8d26bbf99226a05020a1828f5c8a6cf6fed4d2"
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
