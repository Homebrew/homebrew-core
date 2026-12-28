class MercuryCli < Formula
  desc "CLI interface for Mercury banking"
  homepage "https://github.com/MercuryTechnologies/mercury-cli"
  url "https://github.com/MercuryTechnologies/mercury-cli/archive/refs/tags/v0.19.0.tar.gz"
  sha256 "ec14a1335b25908b692764fa45e366739702a245413fe0ce6d9a68a5c1ab8724"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "e4b5253400288560e5ff70f51f97012dca938b5c413b362986af05f2230b22f1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f95375673b01abc7449cc586cecbaa2fb395aad7f64da4ccc72a5ff64fedce7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f95375673b01abc7449cc586cecbaa2fb395aad7f64da4ccc72a5ff64fedce7f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f95375673b01abc7449cc586cecbaa2fb395aad7f64da4ccc72a5ff64fedce7f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1318d6b4bdb87f7d2a1ae3e1bfb5c77410426cd24797652c6e063c4044fc3df2"
    sha256 cellar: :any,                 x86_64_linux:      "45b5c6d8b9a44e4fb9b146f88c09eb465a18239ee6106db3f13797cdeb8159b9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"mercury"), "./cmd/mercury"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mercury --version")
    assert_match "Authentication Status", shell_output("#{bin}/mercury status 2>&1")
    assert_match "Your dedication to modern banking has not gone unnoticed", pipe_output("#{bin}/mercury hat 2>&1")
  end
end
