class Kcov < Formula
  desc "Code coverage tester for compiled programs, Python, and shell scripts"
  homepage "https://simonkagstrom.github.io/kcov/"
  url "https://github.com/SimonKagstrom/kcov/archive/refs/tags/v44.tar.gz"
  sha256 "b3842b5d918699e2ce428be4c8e8232dc4083e2b28a16bf3ecb1d226e25fdb85"
  license "GPL-2.0-or-later"
  head "https://github.com/SimonKagstrom/kcov.git", branch: "master"

  # We check the Git tags because, as of writing, the "latest" release on GitHub
  # is a prerelease version (`pre-v40`), so we can't rely on it being correct.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)*)$/i)
  end

  bottle do
    manifest_sha256 "ea9532104087f984140ed47ee663d2a8f4661d1cd51d052ae353ab40120d4ea7"
    sha256 cellar: :any, arm64_golden_gate: "71383dfd0434d36c4853a7c4f19408fddf716d8883504008e49ba96bd8550ec9"
    sha256 cellar: :any, arm64_tahoe:       "d4ce161d3247776588e98d58aa9940ad56a121ed777a78dba46beaa4715ae1f6"
    sha256 cellar: :any, arm64_sequoia:     "e3342e132efe9c5b167bc94453c2802e91e7669b912986bd0fa62330df9aaa78"
    sha256               arm64_linux:       "0421b561e04657771aabaf23bc8d431ea375399ca2ad0f4db033860799418389"
    sha256               x86_64_linux:      "150d457378f041e533994fdbf2e7a8bedce17ef1ec2a6e92585dad27b918ec57"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build

  depends_on "dwarfutils"
  depends_on "openssl@4"

  uses_from_macos "python" => :build
  uses_from_macos "curl"

  on_linux do
    depends_on "elfutils"
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "cmake", "-S", ".", "-B", "build", "-DSPECIFY_RPATH=ON", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"hello.bash").write <<~BASH
      #!/bin/bash
      echo "Hello, world!"
    BASH

    system bin/"kcov", testpath/"out", testpath/"hello.bash"
    assert_path_exists testpath/"out/hello.bash/coverage.json"
  end
end
