class Pdfcpu < Formula
  desc "PDF processor written in Go"
  homepage "https://pdfcpu.io"
  url "https://github.com/pdfcpu/pdfcpu/archive/refs/tags/v0.16.4.tar.gz"
  sha256 "d10377ca44063427b86732b2cbb110b56d10311e8961bf402889baa942d979ff"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "9c0cff933ab415b1964bc06e1042aced8e2918fcffaacf960a4f370ecce21d28"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6cf18e0bb2a0729ec65f85fa7ffacde8d90ef707c2892f6b30a1d20df132cc34"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6cf18e0bb2a0729ec65f85fa7ffacde8d90ef707c2892f6b30a1d20df132cc34"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6cf18e0bb2a0729ec65f85fa7ffacde8d90ef707c2892f6b30a1d20df132cc34"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4db35030644330a23c40e7c79134fbc4140340b4e31614bd100fc7422a30c92f"
    sha256 cellar: :any,                 x86_64_linux:      "3bfbacfd7cbdabd91231afbdf4b35a5d553a0118e86345328fdcebfef391f4af"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X github.com/pdfcpu/pdfcpu/pkg/pdfcpu.VersionStr=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/pdfcpu"
    generate_completions_from_executable(bin/"pdfcpu", shell_parameter_format: :cobra)
  end

  test do
    config_file = if OS.mac?
      testpath/"Library/Application Support/pdfcpu/config.yml"
    else
      testpath/".config/pdfcpu/config.yml"
    end
    # basic config.yml
    config_file.write <<~YAML
      schemaVersion: 1
      reader15: true
      validationMode: ValidationRelaxed
      eol: EolLF
      encryptKeyLength: 256
      unit: points
    YAML

    assert_match version.to_s, shell_output("#{bin}/pdfcpu version")

    info_output = shell_output("#{bin}/pdfcpu info #{test_fixtures("test.pdf")}")
    assert_match <<~EOS, info_output
      #{test_fixtures("test.pdf")}:
                    Source: #{test_fixtures("test.pdf")}
               PDF version: 1.6
                Page count: 1
                Page sizes: 500.00 x 800.00 points
    EOS

    assert_match "validation ok", shell_output("#{bin}/pdfcpu validate #{test_fixtures("test.pdf")} 2>&1")
  end
end
