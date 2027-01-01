class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.39.1.tar.gz"
  sha256 "48425e9a4d28b744dff7c39356decc38b21752b7eed8a2f0c9c6b35d7fe1d63d"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "5eec30062f5402b37b196c10126bd919e45853ac18aac2f90d08eccbe6a5b594"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f947dcf42de644167453edbce3b9b6d5e15385b8b6cc233cf3e8a082595f0a15"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f947dcf42de644167453edbce3b9b6d5e15385b8b6cc233cf3e8a082595f0a15"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f947dcf42de644167453edbce3b9b6d5e15385b8b6cc233cf3e8a082595f0a15"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e87f90f8167ac667fb6c4ba6d46c5427d7146ecb6bcb7cc2ea78f1abeb400403"
    sha256 cellar: :any,                 x86_64_linux:      "a475ac7b4df1cfe5b0e5c4fcd46089e087a893fe54955b341528fbfc18c643a8"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Avoid building web UI
    ui_path = "internal/server/dist"
    mkdir_p ui_path
    (buildpath/"#{ui_path}/index.html").write "<!DOCTYPE html><html><body><h1>UI not built</h1></body></html>"

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd/skillshare"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/skillshare version")

    assert_match "config not found", shell_output("#{bin}/skillshare sync 2>&1", 1)
  end
end
