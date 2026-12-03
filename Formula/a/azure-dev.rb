class AzureDev < Formula
  desc "Developer CLI that provides commands for working with Azure resources"
  homepage "https://aka.ms/azd"
  url "https://github.com/Azure/azure-dev/archive/refs/tags/azure-dev-cli_1.40.1.tar.gz"
  sha256 "9235659c0648b7a85b8fd3b67872128973521b6582cd702261ef12c3dc437ad0"
  license "MIT"
  head "https://github.com/Azure/azure-dev.git", branch: "main"

  bottle do
    manifest_sha256 "4a7dac1b73f6e70e8ec5b92d337900dd3fd08d32d2913df253cdd9ab3b9ac686"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d82240a3d64bd9ccd1efb90d7216fbc11136c198809f7730a7008a473407e188"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d82240a3d64bd9ccd1efb90d7216fbc11136c198809f7730a7008a473407e188"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d82240a3d64bd9ccd1efb90d7216fbc11136c198809f7730a7008a473407e188"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9eda85b3245a24907715fe6e96f31d3a384e7ec7caaf38b891aff82817267e35"
    sha256 cellar: :any,                 x86_64_linux:      "9d9537308a4bb23777a9c8610e2f36cbc8b2df29c6981f85bc5edbaaf4dfd52f"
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
