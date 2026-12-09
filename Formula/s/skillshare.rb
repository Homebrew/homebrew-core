class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.2.tar.gz"
  sha256 "0ac4e24c4a67b70a012f674de320371ae70867a1446fc969ff059d45d17ef780"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "02d26acbbdb574da6d4e25b88be99cfc277e547e114cf4fa34336740b99fde30"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "321c749571d4e9e7f068bbbd500d8db82290b1c8b4a86b264b9f2c043f5b259a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "321c749571d4e9e7f068bbbd500d8db82290b1c8b4a86b264b9f2c043f5b259a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "321c749571d4e9e7f068bbbd500d8db82290b1c8b4a86b264b9f2c043f5b259a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9d52c42cfdf3c73cc584214410943f5f8bc6c343392f4929f7a2171dab432c54"
    sha256 cellar: :any,                 x86_64_linux:      "b8af4cc9a604b266659b662a1446c5529d1f3153a205dd4a8b773b9cbc1b1aeb"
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
