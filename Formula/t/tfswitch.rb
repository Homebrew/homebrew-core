class Tfswitch < Formula
  desc "Command-line tool to switch between Terraform versions"
  homepage "https://tfswitch.warrensbox.com"
  url "https://github.com/warrensbox/terraform-switcher/archive/refs/tags/v1.22.0.tar.gz"
  sha256 "1d3dad0361b2b824a56f11956f9f7c8791aecaa8123285b70a8af9533e74f297"
  license "MIT"
  head "https://github.com/warrensbox/terraform-switcher.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "fb7a5da189af71862f9acc16355d6837dcb30cb6eaa117e33a3b2893809d440f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7793ed0ab651b97d149bb6f9b65e2a4831bf74ad91878d32108229eefceff199"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7793ed0ab651b97d149bb6f9b65e2a4831bf74ad91878d32108229eefceff199"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7793ed0ab651b97d149bb6f9b65e2a4831bf74ad91878d32108229eefceff199"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "03b85a59d67ea8d2dab81f6aeb916094ecdd4d6bf40d373928502b06bfd940e1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "fa3c81c6bbcfba7a883d69c3e873cde2b0fb250db5bbbfdc8108fc3f1bcb030c"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}")

    bash_completion.install "completions/tfswitch.bash"
    fish_completion.install "completions/tfswitch.fish"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tfswitch --version")

    (testpath/"versions.tf").write <<~HCL
      terraform {
        required_version = "~> 1.5.0"
      }
    HCL
    assert_match 'Version "1.5.7" matches requirement "~> 1.5.0"',
                 shell_output("#{bin}/tfswitch --match-version-requirement 1.5.7 2>&1")
    assert_match 'Version "1.6.0" mismatches requirement "~> 1.5.0"',
                 shell_output("#{bin}/tfswitch --match-version-requirement 1.6.0 2>&1", 2)
  end
end
