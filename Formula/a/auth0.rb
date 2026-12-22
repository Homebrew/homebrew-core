class Auth0 < Formula
  desc "Build, manage and test your Auth0 integrations from the command-line"
  homepage "https://auth0.github.io/auth0-cli"
  url "https://github.com/auth0/auth0-cli/archive/refs/tags/v1.42.0.tar.gz"
  sha256 "5f09fc60182116b735ecf6428541ccb8d1f3bdf5840fb6dbe87438c1245dee98"
  license "MIT"
  head "https://github.com/auth0/auth0-cli.git", branch: "main"

  bottle do
    manifest_sha256 "92d2d6dfa616ec33183e9f9de19336cc01f3c70c0b5903d0cd13996435150ebd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d0dff06926f32cb59ea1cbf1f3d8644b760909b2d76b7d5062e94e8cab71cd18"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d0dff06926f32cb59ea1cbf1f3d8644b760909b2d76b7d5062e94e8cab71cd18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d0dff06926f32cb59ea1cbf1f3d8644b760909b2d76b7d5062e94e8cab71cd18"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5474ac9afdc0e707de6d21cf71b1781047464d510845dd168220483b333119c8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8aa3e2b11d010e6d2b7808b1786ccbee2e57ec6563f3e77d0f52bee95bbab5fd"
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
