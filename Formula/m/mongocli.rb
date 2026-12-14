class Mongocli < Formula
  desc "MongoDB CLI enables you to manage your MongoDB in the Cloud"
  homepage "https://www.mongodb.com/docs/mongocli/current/"
  url "https://github.com/mongodb/mongodb-cli/archive/refs/tags/v2.0.13.tar.gz"
  sha256 "ae7962540de408299dd45eaad743595e7a31f71203a4bc41a344c1b052cfada3"
  license "Apache-2.0"
  head "https://github.com/mongodb/mongodb-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "1af6984e645f2ee8e61b25607987d5c07d69945a31626d38e0f5753f1f1ee67f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b96148da60b87865baa3d3d09dc6d89c11a1f904057122ffe849d209a0f6a9c5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27edf34ec51abbcf6a86daac4cf7d49b82d718e024da8c8888abf6a0725d60ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5444cae5c906a434a3297158dd687756386eb96c4e87d398fb98ce1ada5734c3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "854e3a7d980c520d8e12e441bd205e5ef9c310e785a93afb4007c8aea4281bdc"
    sha256 cellar: :any,                 x86_64_linux:      "35981970677b98cb33f5b110ffd84aec2626453fb432ade6cfc7cf8a03748902"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    with_env(
      MCLI_VERSION: version.to_s,
      MCLI_GIT_SHA: "homebrew-release",
    ) do
      system "make", "build"
    end
    bin.install "bin/mongocli"

    generate_completions_from_executable(bin/"mongocli", shell_parameter_format: :cobra)
  end

  test do
    assert_match "mongocli version: #{version}", shell_output("#{bin}/mongocli --version")
    assert_match "Error: this action requires authentication", shell_output("#{bin}/mongocli iam projects ls 2>&1", 1)
    assert_match "PROFILE NAME", shell_output("#{bin}/mongocli config ls")
  end
end
