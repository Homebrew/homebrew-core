class Faudio < Formula
  desc "Accuracy-focused XAudio reimplementation for open platforms"
  homepage "https://fna-xna.github.io/"
  url "https://github.com/FNA-XNA/FAudio/archive/refs/tags/26.12.tar.gz"
  sha256 "34686965d6bcf0199c96bff25a17b00513bb032d6340aaf9b81d74f12e4f14dc"
  license "Zlib"
  head "https://github.com/FNA-XNA/FAudio.git", branch: "master"

  bottle do
    manifest_sha256 "fbc74b655ab31aec7fe831c9c46ae62f9bcda77ee507c3c88c578954abaf0287"
    sha256 cellar: :any, arm64_golden_gate: "2724e0dbd4b556cce4ddb28cd8e354b6ff84de9d4e5d197bdefff0d0509a72a2"
    sha256 cellar: :any, arm64_tahoe:       "9e4b036021c577e53501e88ae9e5b6709bd649072e4d35a90d58d4ac084e980b"
    sha256 cellar: :any, arm64_sequoia:     "b8d3d32bbd326faf593f69a4f49aa3181a75de5e14d191f671f183c64418b0a1"
    sha256 cellar: :any, arm64_linux:       "a72066718b8d25a7f4564501756764cb48d65dfef57f3b451a459e6893d72af1"
    sha256 cellar: :any, x86_64_linux:      "9f702df03c4b2d4dd5ed289101237a58ed39e711175c11a2e50d841112375ab0"
  end

  depends_on "cmake" => :build
  depends_on "sdl3"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <FAudio.h>
      int main(int argc, char const *argv[])
      {
        FAudio *audio;
        return FAudioCreate(&audio, 0, FAUDIO_DEFAULT_PROCESSOR);
      }
    C
    system ENV.cc, "test.c", "-L#{lib}", "-lFAudio", "-o", "test"
    system "./test"
  end
end
