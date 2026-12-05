class Forcecli < Formula
  desc "Command-line interface to Force.com"
  homepage "https://force-cli.herokuapp.com/"
  url "https://github.com/ForceCLI/force/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "abb74bba5b9893b8396ca5aeba93d981c0fc99c57d6d2668041dd19e29167a5e"
  license "MIT"
  head "https://github.com/ForceCLI/force.git", branch: "master"

  bottle do
    manifest_sha256 "632bc7794ad49629e4c4765fe1ab098cfd432c63d43774f9da9ce6d8b9a6ddb0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "39ea4938b0bf9c3ca6bf28b57f843fb441c6e2e2e1d9aa3324c1073f4688e76d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39ea4938b0bf9c3ca6bf28b57f843fb441c6e2e2e1d9aa3324c1073f4688e76d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "39ea4938b0bf9c3ca6bf28b57f843fb441c6e2e2e1d9aa3324c1073f4688e76d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "631daa98c8677caa45c8a1ee2b4bdad76d317d8a047f889ab8f0ec7ff76492f2"
    sha256 cellar: :any,                 x86_64_linux:      "9bdb802caf1faacbfd8fe7ac8e782b33718aa6d7de54406ca8fa6dd2ce2854ef"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"force")

    generate_completions_from_executable(bin/"force", shell_parameter_format: :cobra)
  end

  test do
    assert_match "ERROR: Please login before running this command.",
                 shell_output("#{bin}/force active 2>&1", 1)
  end
end
