class Massdriver < Formula
  desc "Manage applications and infrastructure on Massdriver Cloud"
  homepage "https://www.massdriver.cloud/"
  url "https://github.com/massdriver-cloud/mass/archive/refs/tags/2.7.2.tar.gz"
  sha256 "7025ff76d14e307bdbc8b24af298135ff2aa80343ef5ef20d4a82f9bfdc6c8cb"
  license "Apache-2.0"
  head "https://github.com/massdriver-cloud/mass.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "77ca525df6ebb5212cabf74ad5328100d8c1940257a5a7cf5e192f2a85d1f21e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7240aa60cff5a0e6230141170cf7ec6e8da651f71f2dd0acc3e278a680fe3a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a7240aa60cff5a0e6230141170cf7ec6e8da651f71f2dd0acc3e278a680fe3a3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a7240aa60cff5a0e6230141170cf7ec6e8da651f71f2dd0acc3e278a680fe3a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9291dcbb3c974ce092647cc47631769ff1a082128632c258313ab8afdfd46a18"
    sha256 cellar: :any,                 x86_64_linux:      "6acc7f779edb1357792676ae9812c7a76777b94e70fbd0165ed8f9eaed7860e0"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/massdriver-cloud/mass/internal/version.version=#{version}
      -X github.com/massdriver-cloud/mass/internal/version.gitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"mass")

    generate_completions_from_executable(bin/"mass", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mass version")

    ENV["MASSDRIVER_ORGANIZATION_ID"] = "homebrew"
    ENV["MASSDRIVER_API_KEY"] = "test"
    output = shell_output("#{bin}/mass bundle build 2>&1", 1)
    assert_match "Error: open massdriver.yaml: no such file or directory", output
  end
end
