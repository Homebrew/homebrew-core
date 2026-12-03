class Boring < Formula
  desc "Simple command-line SSH tunnel manager that just works"
  homepage "https://alebeck.github.io/boring/"
  url "https://github.com/alebeck/boring/archive/refs/tags/v0.18.3.tar.gz"
  sha256 "3312fd5730bf31d9cf2bd38d9ebb8d0136f20f96d02a42e5bb0eb28512be4b1f"
  license "MIT"
  head "https://github.com/alebeck/boring.git", branch: "main"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "14f996f6d98fc3e9aea2defad8e4ae1fa23ef08aa2fbf43fed5e8644fca4e26d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8b3575ca05245970a3e05d3a2f4059696da0eff9de90027af73f632e42c42880"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8b3575ca05245970a3e05d3a2f4059696da0eff9de90027af73f632e42c42880"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b3575ca05245970a3e05d3a2f4059696da0eff9de90027af73f632e42c42880"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ed12258ffaadb642fe2257f8a516b5d5ec4a249ade5c3b62848bd0ed40586d75"
    sha256 cellar: :any,                 x86_64_linux:      "d91c483315980d76b9a111325cfc05bd81294356a2aa2e98c27ce2a2f1ae9ebd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/alebeck/boring/internal/buildinfo.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/boring"

    generate_completions_from_executable(bin/"boring", "--shell")
  end

  post_install_steps do
    terminate_process "boring", must_succeed: false
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/boring version")

    (testpath/(OS.linux? ? ".config/boring" : "")/".boring.toml").write <<~TOML
      [[tunnels]]
      name = "dev"
      local = "9000"
      remote = "localhost:9000"
      host = "dev-server"
    TOML

    # Keep the daemon socket inside testpath, the only place the test sandbox allows unix sockets
    ENV["BORING_SOCK"] = testpath/"boringd.sock"
    assert_match "dev   9000   ->  localhost:9000  dev-server", shell_output("#{bin}/boring list")
  end
end
