class CadenceWorkflow < Formula
  desc "Distributed, scalable, durable, and highly available orchestration engine"
  homepage "https://cadenceworkflow.io/"
  url "https://github.com/cadence-workflow/cadence.git",
      tag:      "v1.4.6",
      revision: "38f144ab0fbea13b9e26d4267a67e6adef66e350"
  license "Apache-2.0"
  head "https://github.com/cadence-workflow/cadence.git", branch: "master"

  # Upstream creates releases that use a stable tag (e.g., `v1.2.3`) but are
  # labeled as "pre-release" on GitHub before the version is released, so it's
  # necessary to use the `GithubLatest` strategy.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "92aef75b8aaa8fb75a3455bd87e13679717d1372392e83188e6ea0163bc6ae36"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "77a44358c215281c7f191695c5bf1e8a82993011f0bbea81200669c4b1fa2230"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "068c095affc7d31b44ebd6e5a8a4088af3fd9de56dde33cf09de9441d560982f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "671f8a77241bbab443a7d1d385c8a3b2384c8d8540ef26c045678d1adc61e444"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "98dc255a8a8b8499f228907b990f87c40558c8353057aedb84f5f5f9f407ee46"
    sha256 cellar: :any,                 x86_64_linux:      "379d20d2f7db3b89b57f508e38ad7baaa6d5b2347ecd2ccb6310d66b6ea35b3a"
  end

  depends_on "go" => :build

  conflicts_with "cadence", because: "both install an `cadence` executable"

  # `test do` block binds a local port
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make", ".just-build"
    make_args = %w[
      cadence
      cadence-server
      cadence-canary
      cadence-sql-tool
      cadence-cassandra-tool
    ]
    make_args << "EMULATE_X86=" unless Hardware::CPU.intel?
    system "make", *make_args

    bin.install "cadence"
    bin.install "cadence-server"
    bin.install "cadence-canary"
    bin.install "cadence-sql-tool"
    bin.install "cadence-cassandra-tool"

    (etc/"cadence").install "config", "schema"
  end

  test do
    output = shell_output("#{bin}/cadence-server start 2>&1", 1)
    assert_match "no config files found within ./config", output

    output = shell_output("#{bin}/cadence --domain samples-domain domain desc 2>&1", 1)
    assert_match "Error: Operation DescribeDomain failed", output
  end
end
