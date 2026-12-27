class Lz4 < Formula
  desc "Extremely Fast Compression algorithm"
  homepage "https://lz4.github.io/lz4/"
  url "https://github.com/lz4/lz4/archive/refs/tags/v1.12.0.tar.gz"
  mirror "http://fresh-center.net/linux/misc/lz4-1.12.0.tar.gz"
  mirror "http://fresh-center.net/linux/misc/legacy/lz4-1.12.0.tar.gz"
  sha256 "90da509d3f0e5d4c6457ab1046a32c986a8e0785ab899086df1cffbcc2220954"
  license "BSD-2-Clause"
  compatibility_version 1
  head "https://github.com/lz4/lz4.git", branch: "dev"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "2a269d8a51916b85dddee53d18310b7576d8757156e936197386a04263e22579"
    sha256 cellar: :any, arm64_golden_gate: "bdeb8fe76add1adc73400a7616a6394baa2e7eb071f6b38c03cfd26ebb631044"
    sha256 cellar: :any, arm64_tahoe:       "39c5a14a9a3b9254faffac6a3a7dc282860a02cd13660975506c7421278e56bb"
    sha256 cellar: :any, arm64_sequoia:     "e2405182df5da832736e4540e80eea06b9494a8bd6befe6729b8d9c9e7d3b701"
    sha256 cellar: :any, arm64_linux:       "9042434674b5044870d3000d53c9fa78936784b59f94da5f609ad47762e17174"
    sha256 cellar: :any, x86_64_linux:      "5b7ca6470ff304fffb1050ad0e898fed930655740b94bbc4f25051217b70d1da"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}"
    # Prevent dependents from hardcoding Cellar paths.
    inreplace lib/"pkgconfig/liblz4.pc", prefix, opt_prefix

    # We use CMake for package configuration files. These are currently needed to build `tiledb`.
    # The Makefile is used for everything else as official build system and installs multi-threaded CLI.
    ENV["DESTDIR"] = buildpath
    system "cmake", "-S", "build/cmake", "-B", "build",
                    "-DBUILD_SHARED_LIBS=ON",
                    "-DBUILD_STATIC_LIBS=ON", # for LZ4::lz4_static target
                    "-DLZ4_BUILD_CLI=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build" # needed to run `--install` which rewrites build path in .cmake file
    system "cmake", "--install", "build"
    lib.install File.join(buildpath, lib, "cmake")
  end

  test do
    input = "testing compression and decompression"
    compressed = pipe_output(bin/"lz4", input)
    refute_empty compressed
    decompressed = pipe_output("#{bin}/lz4 -d", compressed)
    assert_equal decompressed, input

    # Make sure lz4 executable is built multi-threaded
    assert_match "multithread", shell_output("#{bin}/lz4 -V")
  end
end
