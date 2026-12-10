class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.4.tar.gz"
  sha256 "9014b06d59b14ff81a7da6ece5cf0e58b6dbc1979c61719158c93d32dda484ad"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "f7963362888e14176992fb02038a39ab273883ca96de8e6531417560a5cabf2b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ed12a9dd147138f65309befb09d3066cd2191b76d3b4d34672cfa5e08cb248f2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed12a9dd147138f65309befb09d3066cd2191b76d3b4d34672cfa5e08cb248f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ed12a9dd147138f65309befb09d3066cd2191b76d3b4d34672cfa5e08cb248f2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f75ee453b5589ccb607bca4860d8f49ad88f6726927ae9b72492659acb1e9a2"
    sha256 cellar: :any,                 x86_64_linux:      "b40d93073d9c431852e8c98d7015259b4e40e723da83b51f4db750cb8f895a90"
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
