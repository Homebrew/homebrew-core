class Asc < Formula
  desc "Fast, lightweight CLI for App Store Connect"
  homepage "https://asccli.sh"
  url "https://github.com/rorkai/App-Store-Connect-CLI/archive/refs/tags/7.21.4.tar.gz"
  sha256 "2324a14e1528851cf8dbe4d1a79dd6f92558a0df678d3439d11e867d96cf6d01"
  license "MIT"
  head "https://github.com/rorkai/App-Store-Connect-CLI.git", branch: "main"

  bottle do
    manifest_sha256 "80223384e6fbc94d575302f72d09e127252773161cd2eb6f203492b85c8d9b0a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d8564e57fa9c9661b63ef91d5587b614c30580635307f42f704b3fefad3e335f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cb2a3e58da25ace113b1b66e6d627290862cf54ba049745332532b4479ce0e6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "181925a8426bde5af5a5ee63e918e86c69589cb390f01e0ca3e2017e394a462d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dd5b2794a2d794465319fa47bded2c94750240af0a76de29f438b987b2153c9f"
    sha256 cellar: :any,                 x86_64_linux:      "d4c9f4678df6f219b7784e8612795b6c736f007b8234693720d823dab74370f8"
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
