class Copa < Formula
  desc "Tool to directly patch container images given the vulnerability scanning results"
  homepage "https://project-copacetic.github.io/copacetic/"
  url "https://github.com/project-copacetic/copacetic/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "2e287a8bbfffb9e06af57674e7b9a80c8d4ff3ca9587ad61f93a7d0bd0b01f08"
  license "Apache-2.0"
  head "https://github.com/project-copacetic/copacetic.git", branch: "main"

  bottle do
    manifest_sha256 "a134ba9cc76a4521c8220207e398bc82e57274d9759a3222b544d2669149c95c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f991f5d22f9a81a64f57dc11b406be2cc753497619b38998449e62257c866045"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f991f5d22f9a81a64f57dc11b406be2cc753497619b38998449e62257c866045"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f991f5d22f9a81a64f57dc11b406be2cc753497619b38998449e62257c866045"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bff964745580cbb47eacf1549fe2126cc3b50dcb9c92c9c3cd48d4324a93d390"
    sha256 cellar: :any,                 x86_64_linux:      "b79cf160b6c751664051bac947992ae1690e2f1aeb3d64aec0176a87d97bd155"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/project-copacetic/copacetic/pkg/version.GitVersion=#{version}
      -X github.com/project-copacetic/copacetic/pkg/version.GitCommit=#{tap.user}
      -X github.com/project-copacetic/copacetic/pkg/version.BuildDate=#{time.iso8601}
      -X main.version=#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"copa", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"report.json").write <<~JSON
      {
        "SchemaVersion": 2,
        "ArtifactName": "nginx:1.21.6",
        "ArtifactType": "container_image"
      }
    JSON
    output = shell_output("#{bin}/copa patch --image=mcr.microsoft.com/oss/nginx/nginx:1.21.6  \
                          --report=report.json 2>&1")
    assert_match "Image is already up-to-date. No patch was applied.", output

    assert_match version.to_s, shell_output("#{bin}/copa --version")
  end
end
