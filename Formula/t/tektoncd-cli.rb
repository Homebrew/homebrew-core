class TektoncdCli < Formula
  desc "CLI for interacting with TektonCD"
  homepage "https://github.com/tektoncd/cli"
  url "https://github.com/tektoncd/cli/archive/refs/tags/v0.47.1.tar.gz"
  sha256 "2a5d2ff6160528759c2d021c1b6e2cb5c428980734f615c482dc2a93118492d9"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "f576c5d5491234a5e7823b96faa9b09855ee87a1ec2194b2796b772577f7ca32"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71c535b428091bac084ae31c5e97b81574ef3426dc875a3c063a5a0069788483"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c403747cadc243569627fdf918656b7caa7a541424bc61f30cf1b9f2ef963f83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "bf0815cfb053bbca4b5e5472e74ed502581b4dc52b98006c0bd3d8d710405980"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cfde2a6879f2dd7d2c2a8082b2db215334625e3b21dde00be467540d16acd656"
    sha256 cellar: :any,                 x86_64_linux:      "ccaeeea46b4866704ac7f7dd962e7a1ca375eb6457b199298209a64ec1e391af"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    system "make", "bin/tkn"
    bin.install "bin/tkn"

    generate_completions_from_executable(bin/"tkn", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/tkn pipelinerun describe homebrew-formula 2>&1", 1)
    assert_match "Error: Couldn't get kubeConfiguration namespace", output
  end
end
