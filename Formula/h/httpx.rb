class Httpx < Formula
  desc "Fast and multi-purpose HTTP toolkit"
  homepage "https://github.com/projectdiscovery/httpx"
  url "https://github.com/projectdiscovery/httpx/archive/refs/tags/v1.13.0.tar.gz"
  sha256 "725fb9a9b3ca38ba160bd6dc2f644a7357abef7466d2ef102f83c10ad2521ba5"
  license "MIT"
  head "https://github.com/projectdiscovery/httpx.git", branch: "dev"

  bottle do
    manifest_sha256 "9a04d54179c6a74f0d8170fa40e32fe0a90f783365638dc3cd436378750edb63"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d98f29000e3d97d2179e295b18d6208dfb0a3551afa9b7e0c745d0c2e7360917"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "23686b46ee77a7fcc2af3c514dbecb16a34f68b6c51ee9e3c97215fdafc2f985"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cb44ecb5a4e3cbbcfbf8fe332c557a282245775cc3ad35cec35dabc70b503289"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8bc149a10dea6fece893eae8247e9f2f656f528bf36d5729c8c3557dbf95c058"
    sha256 cellar: :any,                 x86_64_linux:      "a8b24b3240afddc350e5247a8712521faa52a870ab9b6557379680eaf9553697"
  end

  depends_on "go" => :build

  # `test do` block probes example.org
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/httpx"
  end

  test do
    output = JSON.parse(shell_output("#{bin}/httpx -silent -title -json -u example.org"))
    assert_equal 200, output["status_code"]
    assert_equal "Example Domain", output["title"]
  end
end
