class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.38.8.tar.gz"
  sha256 "b3b9e6cf6526a602b79aba2e86c65901cc81718fc480df0cf34332e87eae5801"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "e762fbe53a45d3c664800f480f8bb360a8c10b3ad4bfd34907fba92a5b20106e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "982da1436074de0a33bc9b8adb7accf09f551d207e4731e9b87bcac7e700cebb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "982da1436074de0a33bc9b8adb7accf09f551d207e4731e9b87bcac7e700cebb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "982da1436074de0a33bc9b8adb7accf09f551d207e4731e9b87bcac7e700cebb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "22a9d7766de6a6cc3fbeedd888baa7f9069d865916870de3f55b3a093c6497ff"
    sha256 cellar: :any,                 x86_64_linux:      "220e21e49228c8555c2ffd675644faa18bebfb6fc1b1c2c8c86605045124a459"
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
