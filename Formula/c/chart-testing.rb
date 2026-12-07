class ChartTesting < Formula
  desc "Testing and linting Helm charts"
  homepage "https://github.com/helm/chart-testing"
  url "https://github.com/helm/chart-testing.git",
      tag:      "v3.15.0",
      revision: "c65afcebd6649d48179fc8b30db34fa9b1459cce"
  license "Apache-2.0"
  head "https://github.com/helm/chart-testing.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "886a4c9145343ed2fffa10250b7ec68b1ea11ffe9f0dc87c57fb01926bcac9d9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3640c66db8a97f6080b7aed6c978420dd17a5ce469f1fee1cc6130b993e56e41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3640c66db8a97f6080b7aed6c978420dd17a5ce469f1fee1cc6130b993e56e41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3640c66db8a97f6080b7aed6c978420dd17a5ce469f1fee1cc6130b993e56e41"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5942ce78b0dc4d2e85fb91beb42adcbf064094b817a8d8ba8ac9dcb22e89f83"
    sha256 cellar: :any,                 x86_64_linux:      "9f5ee609f468254243f251003196bc389b4568595a20c5bf0d5585581511edd6"
  end

  depends_on "go" => :build
  depends_on "helm" => :test
  depends_on "yamllint" => :test
  depends_on "yamale"

  conflicts_with "coreos-ct", because: "both install `ct` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Fix default search path for configuration files, needed for ARM
    inreplace "pkg/config/config.go", "/usr/local/etc", etc
    ldflags = %W[
      -X github.com/helm/chart-testing/v#{version.major}/ct/cmd.Version=#{version}
      -X github.com/helm/chart-testing/v#{version.major}/ct/cmd.GitCommit=#{Utils.git_head}
      -X github.com/helm/chart-testing/v#{version.major}/ct/cmd.BuildDate=#{time.strftime("%F")}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"ct"), "./ct"
    etc.install "etc" => "ct"
    generate_completions_from_executable(bin/"ct", shell_parameter_format: :cobra)
  end

  test do
    assert_match "Lint and test", shell_output("#{bin}/ct --help")
    assert_match(/Version:\s+#{version}/, shell_output("#{bin}/ct version"))

    # Lint an empty Helm chart that we create with `helm create`
    system "helm", "create", "testchart"
    output = shell_output("#{bin}/ct lint --charts ./testchart --validate-chart-schema=false " \
                          "--validate-maintainers=false").lines.last.chomp
    assert_match "All charts linted successfully", output
  end
end
