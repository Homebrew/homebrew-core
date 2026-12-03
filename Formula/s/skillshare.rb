class Skillshare < Formula
  desc "Sync skills across AI CLI tools"
  homepage "https://skillshare.runkids.cc"
  url "https://github.com/runkids/skillshare/archive/refs/tags/v0.36.2.tar.gz"
  sha256 "84858288f9cffba6b24fa037220f676597d883edbf0c17c01ad26d8c24759f53"
  license "MIT"
  head "https://github.com/runkids/skillshare.git", branch: "main"

  bottle do
    manifest_sha256 "7e2b3c5cb01ff775dfc10be0ec1e9b9b0665ec5a9ddb0e14cb445fc16957c44a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0b45f9c5a3842b33e61b9815140ae87222bcbf02b2e8a711b195c899aba14c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a0b45f9c5a3842b33e61b9815140ae87222bcbf02b2e8a711b195c899aba14c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0b45f9c5a3842b33e61b9815140ae87222bcbf02b2e8a711b195c899aba14c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d54637f68645b7a6633a161ca95e6792bf259a6c9d65f27cfc5bb59aca491908"
    sha256 cellar: :any,                 x86_64_linux:      "4ba947adf542fae658df1878ca35a1e6f096bd2b0bf3279112244df4c68f6dac"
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
