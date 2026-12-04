class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.37.1.tar.gz"
  sha256 "2555749c68326dd80f597a13026b2c7bb776ef43b73e1d4ef8a588add4e8ebf3"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "f635522eba4cf8ef974df7e0848ca1ef6a054dfc592669a9507a19ef968d6b07"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "35f212c6026b8895ae2c6d61b3c0afd238e7b193a76984ae432df98ca86a606d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "35f212c6026b8895ae2c6d61b3c0afd238e7b193a76984ae432df98ca86a606d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "35f212c6026b8895ae2c6d61b3c0afd238e7b193a76984ae432df98ca86a606d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f9148855fb5500e22cf9ab09e06b70a9e39ca546306614dce8c9214e819a108c"
    sha256 cellar: :any,                 x86_64_linux:      "877e61e45e8e3344ebde66d426bd8d2133fb06ac692adebd46d271ae9d382c18"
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
