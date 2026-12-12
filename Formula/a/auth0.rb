class Auth0 < Formula
  desc "Build, manage and test your Auth0 integrations from the command-line"
  homepage "https://auth0.github.io/auth0-cli"
  url "https://github.com/auth0/auth0-cli/archive/refs/tags/v1.41.0.tar.gz"
  sha256 "40cd6fdd7008bac1b2987cd126513f976b8a51edcf3a24d09be32dd263e81ead"
  license "MIT"
  head "https://github.com/auth0/auth0-cli.git", branch: "main"

  bottle do
    manifest_sha256 "e2908db2563af97467355c2dd0e16ac61dbc4d53f6a4ec27e2040ac8a7d7173a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "eeb3050a8fab3d57696019456216a4c241555c804ba36afdd53a3f3c7ca96277"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "eeb3050a8fab3d57696019456216a4c241555c804ba36afdd53a3f3c7ca96277"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eeb3050a8fab3d57696019456216a4c241555c804ba36afdd53a3f3c7ca96277"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "982da6ceb93177907d1f9019bcdc95316f0449f6fe75da2b9b27f4965c97725b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5162f5b63d27a0c02a26747a8291a6e6d7fc76ad9a46962fb3bc916eab7ae9e3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = %W[
      -X github.com/auth0/auth0-cli/internal/buildinfo.Version=#{version}
      -X github.com/auth0/auth0-cli/internal/buildinfo.Revision=#{tap.user}
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/auth0"

    generate_completions_from_executable(bin/"auth0", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/auth0 --version")

    # Without a tenant configured, the CLI exits non-zero with a clear message.
    output = shell_output("#{bin}/auth0 apps list 2>&1", 1)
    assert_match "Config.json file is missing", output
  end
end
