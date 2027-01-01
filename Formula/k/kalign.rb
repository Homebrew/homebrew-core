class Kalign < Formula
  desc "Fast multiple sequence alignment program for biological sequences"
  homepage "https://github.com/TimoLassmann/kalign"
  url "https://github.com/TimoLassmann/kalign/archive/refs/tags/v4.0.2.tar.gz"
  sha256 "461fa9dde5902b6a5bbb46a13a34e569af161bc679e6ed46924829f74e356bae"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "efe32c9858e7331864ee332e81288b1c82aa23b89f888650ecf0597ae38f23a2"
    sha256 cellar: :any, arm64_golden_gate: "aa24058a1afcb77c63941a7074482b385d2207c720969746122a084b31c22586"
    sha256 cellar: :any, arm64_tahoe:       "e906f1e3fbe50f9596c0b056560a23724665bc9a99bede089e47ab443fb8d47f"
    sha256 cellar: :any, arm64_sequoia:     "68c45916cd24dff0d9b750a41e830fd82454056e9f3490c8e3236a390c1af451"
    sha256 cellar: :any, arm64_linux:       "0a53631e9f1ab2412810ad1c6b3f6c728087f3914befd038d3a3ee7e60b731e9"
    sha256 cellar: :any, x86_64_linux:      "e5235edaec4c2c352e1595b65f5dda0f26a63334d9d56294b2ac31719be83a16"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    args = %w[
      -DENABLE_AVX=OFF
      -DENABLE_AVX2=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    input = ">1\nA\n>2\nA"
    (testpath/"test.fa").write(input)
    output = shell_output("#{bin}/kalign test.fa")
    assert_match input, output
  end
end
