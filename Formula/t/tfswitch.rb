class Tfswitch < Formula
  desc "Command-line tool to switch between Terraform versions"
  homepage "https://tfswitch.warrensbox.com"
  url "https://github.com/warrensbox/terraform-switcher/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "d439d200b2ba3c2477da073a1de6e8103efb8740cdab9d7eb0ec5c70dc697a56"
  license "MIT"
  head "https://github.com/warrensbox/terraform-switcher.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "d3585d6829aaf242ed26880e8419f2e820c3fd02275bacd4505269f676e91451"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "979430fc9af800b465ae15a026decfe418a4162dea89d83faa45148b52df37b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "979430fc9af800b465ae15a026decfe418a4162dea89d83faa45148b52df37b0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "979430fc9af800b465ae15a026decfe418a4162dea89d83faa45148b52df37b0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7b3e914535587b8986db1dcfab0d988dc44eee8fc24df6a888cbfbfd09b9bf79"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "414c022bf60956fb072cc036de67a42d427532f9380a19c1cc2ba6f631e5fa09"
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
