class Pitchfork < Formula
  desc "CLI for managing daemons with a focus on developer experience"
  homepage "https://pitchfork.jdx.dev"
  url "https://github.com/jdx/pitchfork/archive/refs/tags/v2.38.0.tar.gz"
  sha256 "845377956065e659350ccf5bf322e195c08a7d7d84ae01469c7e65b4440371c7"
  license "MIT"
  head "https://github.com/jdx/pitchfork.git", branch: "main"

  bottle do
    manifest_sha256 "aafd4017080fb35a398cae8aecc7f88cf1259190d0bcfd72e1da87d98955f712"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5c589d5211fe8ce70a6604f8ab82c55b731ddf6523e44eedbd13caed2aa574fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "57d565e275fcd35db4cfbe09dc1b4b42423eadf7d3a5fe89bc509b98c35eb135"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8be46d371608d78fbf0a19d7a9f6d56099dec54db7e7fd779f62ad2a44397c9"
    sha256 cellar: :any,                 arm64_linux:       "a3c2ea0f94102aa34ded43c97c86764a654075fb86728301a65e257bec193a32"
    sha256 cellar: :any,                 x86_64_linux:      "34239e9d163f09a9e6ef130992a5a8bc7e64422abd1672850ce7eb72dd35c68c"
  end

  depends_on "node" => :build
  depends_on "pnpm" => :build
  depends_on "rust" => :build
  depends_on "usage"

  allow_network_access! :test

  def fetch
    cd "ui" do
      system "pnpm", "fetch"
    end
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    cd "ui" do
      system "pnpm", "--offline", "install", "--frozen-lockfile"
      system "pnpm", "build"
    end

    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"pitchfork", "completion")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/pitchfork --version")

    system bin/"pitchfork", "daemons", "add", "brewtest", "--run", "echo brewed", "--ready-output", "brewed"
    config = (testpath/"pitchfork.toml").read
    assert_match 'run = "echo brewed"', config
    assert_match 'ready_output = "brewed"', config

    port = free_port
    pid = spawn bin/"pitchfork", "supervisor", "run", "--web-port", port.to_s
    sleep 1
    assert_match "<title>Pitchfork</title>", shell_output("curl -s http://127.0.0.1:#{port}")
  ensure
    Process.kill("TERM", pid) if pid
  end
end
