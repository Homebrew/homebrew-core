class AzureDev < Formula
  desc "Developer CLI that provides commands for working with Azure resources"
  homepage "https://aka.ms/azd"
  url "https://github.com/Azure/azure-dev/archive/refs/tags/azure-dev-cli_1.40.2.tar.gz"
  sha256 "44a83d2bd004941e6e82aa1ce02b275cebc4d190b958e6e65220383f2e5435fb"
  license "MIT"
  head "https://github.com/Azure/azure-dev.git", branch: "main"

  bottle do
    manifest_sha256 "a3761a8708c0b55e4a70f2b84f2576c7fe7cc0c0563e95ea82ffc0ca396b89be"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e42c85a4e6c1920f989d2ed2522ceb7912d13e8c58aa25b9bddfbbe7e9961e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5e42c85a4e6c1920f989d2ed2522ceb7912d13e8c58aa25b9bddfbbe7e9961e8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5e42c85a4e6c1920f989d2ed2522ceb7912d13e8c58aa25b9bddfbbe7e9961e8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fb2845a4b15559302648924fe7334fafa49f9e1293df6d29294f34e4fbc282d6"
    sha256 cellar: :any,                 x86_64_linux:      "17a22f96eb013eeb9bd0acca7bd8cf6ab25fee12db67387f6621662292622557"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download", "-C", "cli/azd"
  end

  def install
    # install file to be used to determine if azd was installed by brew
    (libexec/".installed-by.txt").write "brew"
    inreplace "cli/azd/pkg/installer/installed_by.go",
              'Join(exeDir, ".installed-by.txt")',
              'Join(exeDir, "..", "libexec", ".installed-by.txt")'

    # Version should be in the format "<version> (commit <commit_hash>)"
    azd_version = if build.stable?
      "#{version} (commit 0000000000000000000000000000000000000000)"
    else
      cli_version = File.read("cli/version.txt").strip
      "#{cli_version} (commit #{Utils.git_head})"
    end
    ldflags = %W[-X "github.com/azure/azure-dev/cli/azd/internal.Version=#{azd_version}"]
    system "go", "build", "-C", "cli/azd", *std_go_args(ldflags:, output: bin/"azd")

    generate_completions_from_executable(bin/"azd", shell_parameter_format: :cobra)
  end

  test do
    ENV["AZURE_DEV_COLLECT_TELEMETRY"] = "no"
    ENV["AZD_DISABLE_PROMPTS"] = "1"
    ENV["AZD_CONFIG_DIR"] = (testpath/"config").to_s

    assert_match version.to_s, shell_output("#{bin}/azd version")

    system bin/"azd", "config", "set", "defaults.location", "eastus"
    assert_match "eastus", shell_output("#{bin}/azd config get defaults.location")

    expected = "Not logged in, run `azd auth login` to login to Azure"
    assert_match expected, shell_output("#{bin}/azd auth login --check-status")
  end
end
