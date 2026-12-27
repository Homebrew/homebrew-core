class Pyscn < Formula
  desc "Intelligent Python Code Quality Analyzer"
  homepage "https://ludo-technologies.github.io/pyscn/"
  url "https://github.com/ludo-technologies/pyscn/archive/refs/tags/v1.35.0.tar.gz"
  sha256 "f8eae73d50bf17df7537c02c07c2e6ca56f34795c4f114c6944cd1c139303107"
  license "MIT"
  head "https://github.com/ludo-technologies/pyscn.git", branch: "main"

  bottle do
    manifest_sha256 "3e360f0f29e20d0b37db9a02e7a47b83cce1d26f6b4136d1151337b00868beaf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9ae81d1696cc7e68d934814de0db5983b981102243d42811ffd890231a3d5d9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3995ca5ecc580f0a310dffdf5ab4e5ca3164f926ece01dc3644ae1f4e9606775"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df9aef1253ccf3621324b3321a8ed004e7cb162f67d3e961e1aaf6f2ee7c4f7e"
    sha256 cellar: :any,                 arm64_linux:       "608b302dcb42620519461033147b12076177a70157f8ecf73ade89daeb6cc4d3"
    sha256 cellar: :any,                 x86_64_linux:      "f3d076c12a5a1ca8330eadc5abee9b5d9b41f80bdd0cd8da11bbda7e46beda96"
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
