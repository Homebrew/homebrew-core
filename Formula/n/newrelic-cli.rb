class NewrelicCli < Formula
  desc "Command-line interface for New Relic"
  homepage "https://github.com/newrelic/newrelic-cli"
  url "https://github.com/newrelic/newrelic-cli/archive/refs/tags/v0.117.4.tar.gz"
  sha256 "959afebc94672c6e4ae748e95a15c5c6977eea197bb9e7fab66366f725425f88"
  license "Apache-2.0"
  head "https://github.com/newrelic/newrelic-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "c64da9dd48916c1ff2a7aee3a2feb8d13cc16ef8b4d82a327d5d7d9868943eed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "87415f7953bc0b9485b74895a2b10c4ace04885926670b87374de5819bbc4857"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e189676dfa6da8a11b1749eb9285c3a6447d023384c8277c97143c9ad3ed5885"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "db4edd7c12d28deaef12e37aa81b7b6b5e95b9d4e784aece5a832453eb2a002c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6031c513d08a20114afd9d20452d20587cff471686e2f37337c64f02414aa40c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4043efb1ea268f6dd3c6071fcff5e420c693b2dcc0ffe079a3965301ff2f10ea"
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
