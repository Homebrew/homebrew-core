class Pyscn < Formula
  desc "Intelligent Python Code Quality Analyzer"
  homepage "https://ludo-technologies.github.io/pyscn/"
  url "https://github.com/ludo-technologies/pyscn/archive/refs/tags/v1.33.4.tar.gz"
  sha256 "b569349a89f5e120e3608b6dbe05e24b335367aa383e191d3a73f01e33aabd8e"
  license "MIT"
  head "https://github.com/ludo-technologies/pyscn.git", branch: "main"

  bottle do
    manifest_sha256 "4a9da86951b518ec0dfb398c2645d6bc7c05fc758b8f8a906bbd2e91389b67d3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4df74ab4c3b4bc8e3d839ac1c4081095c68748f992c5495487f8cdde42970c70"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6795f6913c9cf4ea9c5a0436ad7a889a81efb1a287fe0c01374fcc82bd0d5b38"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cc75fb5fdc3a6f9244690900abaef15295add3d907ac611629240a2fed6483ef"
    sha256 cellar: :any,                 arm64_linux:       "d86116af422177cab40cd28be7d2e40dfa69f53dcfa38dd7245d5845d6ea2861"
    sha256 cellar: :any,                 x86_64_linux:      "cfff48f29c97ccc91ac6cda83c5f435f6de4a2d2e72c9d6820b29a00b8c193a3"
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
