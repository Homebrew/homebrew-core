class Kalign < Formula
  desc "Fast multiple sequence alignment program for biological sequences"
  homepage "https://github.com/TimoLassmann/kalign"
  url "https://github.com/TimoLassmann/kalign/archive/refs/tags/v4.0.1.tar.gz"
  sha256 "336703918b3ccb20d976940aca302887604e97b5dcfaf1bf0fbef80cc33be671"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "4262b2cf1a73417b17bdf7992c92f563ccf15e74574586724018876b987b3768"
    sha256 cellar: :any, arm64_golden_gate: "af9805725ac69dddf6d0d07ca50d43cc5866064ec6dba08c67f497dad4f10392"
    sha256 cellar: :any, arm64_tahoe:       "3830afb12800e4fb620d6539a83b7d9e26560bbcc2036ee9b754e36a31fed601"
    sha256 cellar: :any, arm64_sequoia:     "10a02d5d1e335150902169210e5c6907510a95c53bf28d14f69dc0e43682aad8"
    sha256 cellar: :any, arm64_linux:       "d901052afe62cc5990680fc4713a1b90f7cbaa642a4ccdaa7c21f2271bbd52ae"
    sha256 cellar: :any, x86_64_linux:      "4bb44f52635ece95283560812cd5c897c2614e5a2faadeff11696e1ea2d0228d"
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
