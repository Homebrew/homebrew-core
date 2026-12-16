class AzureDev < Formula
  desc "Developer CLI that provides commands for working with Azure resources"
  homepage "https://aka.ms/azd"
  url "https://github.com/Azure/azure-dev/archive/refs/tags/azure-dev-cli_1.41.0.tar.gz"
  sha256 "0d7dc570a65122425be514e92422611c0e6dba81da088ce48f6b5009f665ab76"
  license "MIT"
  head "https://github.com/Azure/azure-dev.git", branch: "main"

  bottle do
    manifest_sha256 "35a42c287751f129fd476769aae0db984f30569df4d8a1ccff82376796899d63"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8f16dbbcc320df1e7c090cef87634c55413d04ed690580e74324dd47f88c3db3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8f16dbbcc320df1e7c090cef87634c55413d04ed690580e74324dd47f88c3db3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8f16dbbcc320df1e7c090cef87634c55413d04ed690580e74324dd47f88c3db3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c0c8ae2c6ca888ac7d8a9abef11c6582c332875125dfb3fc8ec856baa815a7ee"
    sha256 cellar: :any,                 x86_64_linux:      "dd5cea8fc4088d106f60807df70b34de706b0ab2d56583cbb9b66a5d8224e9e7"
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
