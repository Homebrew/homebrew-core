class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.34.2.tar.gz"
  sha256 "36a2fb86e2420d22a8d35fd2781b239d0ada708a1830299928cde8c3ef772640"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "b5abbdd0d3c47d9a51f9ae746aabc7e04ffea94fef8bd5f3b77a80718f9a957c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "902865fd5c8c4fe35579bda7ec1e34de65c3659fcbc800ed392ecac754b1eb18"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "902865fd5c8c4fe35579bda7ec1e34de65c3659fcbc800ed392ecac754b1eb18"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "902865fd5c8c4fe35579bda7ec1e34de65c3659fcbc800ed392ecac754b1eb18"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "054ad7e2467886b42a5841cc2dd1b11b6500eb47a1025196fa00c10a1e6184df"
    sha256 cellar: :any,                 x86_64_linux:      "ed96e964c44a5e077a86302cb7918de59c1110bef7bbb342b330add0f0a4013f"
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
