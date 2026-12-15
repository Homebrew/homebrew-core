class Kata < Formula
  desc "Local-first, federated issue tracker for humans and coding agents"
  homepage "https://katatracker.com"
  url "https://github.com/kenn-io/kata/releases/download/v0.27.0/kata_0.27.0_source.tar.gz"
  sha256 "4024e3fe2fe420d6df81f4624e3b3043996e472cb8513fa8d629ff0ecabc30da"
  license "MIT"

  bottle do
    manifest_sha256 "1890e0f850d1532ec5181f6172becfb5a7175267b8c760272faaf953519da390"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83096c6dcd9fb21884f8809ccf02e008c4c07304fdebe44e2dac86c3d0a5b8ac"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "83096c6dcd9fb21884f8809ccf02e008c4c07304fdebe44e2dac86c3d0a5b8ac"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83096c6dcd9fb21884f8809ccf02e008c4c07304fdebe44e2dac86c3d0a5b8ac"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5954adfffc3629a394d6fcfccbee3f6764380507746e8b9725e0b2e877311def"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3432c66d1da41cd63aba1486e307ed4302e65485e09011c51b467dedccc88365"
  end

  depends_on "go" => :build

  # `test do` block needs network access for `kata init`
  allow_network_access! :test

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X go.kenn.io/kata/internal/version.Version=v#{version}
      -X go.kenn.io/kata/internal/version.Distribution=homebrew
      -X go.kenn.io/kata/internal/version.BuildDate=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "-mod=vendor", "-buildvcs=false", "./cmd/kata"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kata version")

    ENV["KATA_HOME"] = testpath/"kata-home"
    ENV["KATA_TELEMETRY_ENABLED"] = "0"
    begin
      system bin/"kata", "init", "--project", "homebrew-test"
      system bin/"kata", "create", "Homebrew test issue"
      assert_match "Homebrew test issue", shell_output("#{bin}/kata list")
    ensure
      system bin/"kata", "daemon", "stop"
    end
  end
end
