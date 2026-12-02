class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.3.tar.gz"
  sha256 "20d52e8ede6978ac302133e3e9ab48e4f35dc1e8859efff046078ce569cb2576"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "4dfc5eb713a560f2c91bd0ae081caaaff196f8949d84828e37ab493dc5164975"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8bd5d5aeba53f085ef43099bb2d7e649147e301f89310e52954ac07e78feeae4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "93024cb0c949f70f93efc5f7efadd193904546df693a0922c4f4968678d7951f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c2570b967a7b95b80eec592f4af2fdbf261a292f6f0630a240e932ecaf69e922"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "92a5bfb41232b59dabb4808423ea24389ade787cc3a5f889518b335e1bc93224"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "bedbf26c066071e2c06d6db1622a0133e21ae9f862acc9d00c9fbb6829620be6"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["PROJECT_VER"] = version
    system "make", "compile-only"
    bin.install "bin/#{OS.kernel_name.downcase}/newrelic"

    generate_completions_from_executable(bin/"newrelic", "completion", "--shell")
  end

  test do
    output = shell_output("#{bin}/newrelic config list")

    assert_match "loglevel", output
    assert_match "plugindir", output
    assert_match version.to_s, shell_output("#{bin}/newrelic version 2>&1")
  end
end
