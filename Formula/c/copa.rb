class Copa < Formula
  desc "Tool to directly patch container images given the vulnerability scanning results"
  homepage "https://project-copacetic.github.io/copacetic/"
  url "https://github.com/project-copacetic/copacetic/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "0ab91f17cdd3f92ab8edb843cadd4b5375032ce7657d8c740656d2fc24748fe1"
  license "Apache-2.0"
  head "https://github.com/project-copacetic/copacetic.git", branch: "main"

  bottle do
    manifest_sha256 "7f05e3ad16d690a3c955f593abba38f63a81776638aaff08236d55e66ae3a960"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ab17d0e1edeb1689d5c3f59e9a576be5dd8105ec4811727e58f2c3cda518e22b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ab17d0e1edeb1689d5c3f59e9a576be5dd8105ec4811727e58f2c3cda518e22b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ab17d0e1edeb1689d5c3f59e9a576be5dd8105ec4811727e58f2c3cda518e22b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "59a5f3256c481e19a67f2f6795f0267c8692fd030080ac18916d6ad2e77ce4fe"
    sha256 cellar: :any,                 x86_64_linux:      "a1647efe7634edd9b4544aef865facb6429318ed039a434c85bfdf109669ab45"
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
