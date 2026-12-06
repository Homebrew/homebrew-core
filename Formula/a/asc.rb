class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.14.0.tar.gz"
  sha256 "15e4f7c59cf99a43a330288f48aaf20ec4b42af6e8cf1724b113eb5e82402a19"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "5d2b8db111581c821135e32a40ab1617e9c0a3466644c587781908d3ec61476c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "551764520ddc9c43827484ada980f4ff83005c1578645d0c077ca62570d46bc7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5ec6b89bf9f618524136d753ee43b2261cc0d01347a2a52944ac1e7ab10dee3c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "16f851329adadd310dc9d143c36def3caba7b2108bfb835498cdbad203a8acc6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd3920192bf52b549b7333654fee9ea376978a35b633948d9026ca08a69d4fba"
    sha256 cellar: :any,                 x86_64_linux:      "9a35c40b4be08601f9156c736dca4b1ff6bdcee2b1391d8dc349fbb42468072b"
  end

  depends_on "go" => :build

  conflicts_with "asccli", because: "both install `asc` binaries"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"asc", "completion", "--shell")
  end

  test do
    system bin/"asc", "init", "--path", testpath/"ASC.md", "--link=false"
    assert_path_exists testpath/"ASC.md"
    assert_match "asc cli reference", (testpath/"ASC.md").read
    assert_match version.to_s, shell_output("#{bin}/asc version")
  end
end
