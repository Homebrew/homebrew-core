class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.5.tar.gz"
  sha256 "e53d597a784b0295994a992ac54d6bb5fd7d3cb7a9b9efb958eadb0929d4ddff"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "213f7ebdde6da06af94f0cde092a29d4466a24846513680d7efa98f1c969f421"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "990e933fa9c71169017b291e6a9852c8d4f1d032602890ccddbdc3b4f453cf94"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "990e933fa9c71169017b291e6a9852c8d4f1d032602890ccddbdc3b4f453cf94"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "990e933fa9c71169017b291e6a9852c8d4f1d032602890ccddbdc3b4f453cf94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3baf87d3892713b075d7b9fc290d7f8a2007c32f2202b18f4eb369232aa2e427"
    sha256 cellar: :any,                 x86_64_linux:      "40397235ebfbeab2dd08f243ca7e810dc2260d5fdd702d3aba27a343ac33c336"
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
