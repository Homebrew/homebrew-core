class Fastly < Formula
  desc "Build, deploy and configure Fastly services"
  homepage "https://www.fastly.com/documentation/reference/cli/"
  url "https://github.com/fastly/cli/archive/refs/tags/v17.3.0.tar.gz"
  sha256 "334975c317cbc0f5a847fbc43df8b662eb79014c13a9970c01a78877bb811a3f"
  license "Apache-2.0"
  head "https://github.com/fastly/cli.git", branch: "main"

  bottle do
    manifest_sha256 "8e748e6ff8f4d47bc037f94293430cba24bb3232015ef860181fa593e5e792c6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5d8de634df84f33d755c4eeba9eefc03665ead73e35d514c678efe00fcfc0055"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5d8de634df84f33d755c4eeba9eefc03665ead73e35d514c678efe00fcfc0055"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5d8de634df84f33d755c4eeba9eefc03665ead73e35d514c678efe00fcfc0055"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6b03322bb5ac283f8f7e94cf1aa96c796c3d9e9c3669dbed0ed65c2f6111443a"
    sha256 cellar: :any,                 x86_64_linux:      "df172902f45d2d895a6ad9a4b59103443e7d5986e0e2a5888be09253c02330a1"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    os = Utils.safe_popen_read("go", "env", "GOOS").strip
    arch = Utils.safe_popen_read("go", "env", "GOARCH").strip

    ldflags = %W[
      -X github.com/fastly/cli/pkg/revision.AppVersion=v#{version}
      -X github.com/fastly/cli/pkg/revision.GitCommit=#{tap.user}
      -X github.com/fastly/cli/pkg/revision.GoHostOS=#{os}
      -X github.com/fastly/cli/pkg/revision.GoHostArch=#{arch}
      -X github.com/fastly/cli/pkg/revision.Environment=release
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/fastly"

    generate_completions_from_executable(bin/"fastly", shell_parameter_format: "--completion-script-",
                                                       shells:                 [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fastly version")

    ENV["FASTLY_API_TOKEN"] = "invalid-token"
    output = shell_output("#{bin}/fastly service list 2>&1", 1)
    assert_match "401 Unauthorized", output
  end
end
