class Pyscn < Formula
  desc "Intelligent Python Code Quality Analyzer"
  homepage "https://ludo-technologies.github.io/pyscn/"
  url "https://github.com/ludo-technologies/pyscn/archive/refs/tags/v1.34.0.tar.gz"
  sha256 "114ff77ba9d628adc1fc2dd7b8d3521b2363d0c9cf8a405a6519a87193160e4b"
  license "MIT"
  head "https://github.com/ludo-technologies/pyscn.git", branch: "main"

  bottle do
    manifest_sha256 "60bb380156a9907f81c35aa5d4713e385629772dc57056a77af13ad2fffdfd29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6ca6da4e89f96c8678648d8abbabae060dfb30dd730cbd23353009fe20ae9cd7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "28ede7f3855b4185e7363f52774e8f66b54e6a9678fd0058fc865cc495e98341"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "08bb82324bffcd171be5d7a36a6fbed5cde1b6fa6f82e8e3e658acb1e7a4c8e6"
    sha256 cellar: :any,                 arm64_linux:       "52e3497382c4689b685b44912da26b043f5746d351c785116284bd327f234bc7"
    sha256 cellar: :any,                 x86_64_linux:      "78031f5fff98aa71bece62979e58219211cf836b5e71bec78db05da44aa5a501"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    ldflags = %W[
      -X github.com/ludo-technologies/pyscn/internal/version.Version=#{version}
      -X github.com/ludo-technologies/pyscn/internal/version.Commit=#{tap.user}
      -X github.com/ludo-technologies/pyscn/internal/version.Date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/pyscn"

    generate_completions_from_executable(bin/"pyscn", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pyscn version")

    (testpath/"test.py").write <<~PY
      def add(a, b):
          return a + b

      print(add(2, 3))
    PY

    output = shell_output("#{bin}/pyscn analyze #{testpath}/test.py 2>&1")
    assert_match "Health Score: 100/100 (Grade: A)", output
  end
end
