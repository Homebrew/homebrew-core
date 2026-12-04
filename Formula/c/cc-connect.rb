class CcConnect < Formula
  desc "Bridges local AI coding agents to messaging platforms"
  homepage "https://github.com/chenhg5/cc-connect"
  url "https://github.com/chenhg5/cc-connect/archive/refs/tags/v1.5.5.tar.gz"
  sha256 "22476dc35652cc0385186a62a2451ce910852ed9144c73b5fa174ee1559d3d08"
  license "MIT"

  bottle do
    manifest_sha256 "5c9422a1ac680ecb3b44386f2bcba41408c4c9e42f88af6be88471f33eae5d8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9cc9db9ebea0098f13a6f011080361a1df51629a60177953875c781cd424d932"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9cc9db9ebea0098f13a6f011080361a1df51629a60177953875c781cd424d932"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cc9db9ebea0098f13a6f011080361a1df51629a60177953875c781cd424d932"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3a54e431ab0c87ca3eff617554235c8aab0038f4b4b95796f730d24642817ee5"
    sha256 cellar: :any,                 x86_64_linux:      "cfba0d060814eb4701daed96de3c752999238bde7bc0a9889fc1def378092421"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    cd "web" do
      system "npm", "install", *std_npm_args(prefix: false)
    end
    system "go", "mod", "download"
  end

  def install
    cd "web" do
      system "npm", "run", "build"
    end
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/cc-connect"

    pkgetc.install "config.example.toml" => "config.toml"
  end

  service do
    run [opt_bin/"cc-connect", "--config", etc/"cc-connect/config.toml"]
    working_dir var/"cc-connect"
    keep_alive true
    environment_variables CC_LOG_FILE: var/"log/cc-connect.log", PATH: std_service_path_env
  end

  test do
    assert_match "cc-connect #{version}", shell_output("#{bin}/cc-connect --version")

    (testpath/"config.toml").write <<~TOML
      [[projects]]
      name = "brew-project"

      [projects.agent]
      type = "claudecode"

      [projects.agent.options]
      work_dir = "#{testpath}"
      mode = "default"

      [[projects.platforms]]
      type = "discord"

      [projects.platforms.options]
      token = "MTk4NjIyNDgzNDcOTY3NDUxMg.G8vKqh.xxx..."
    TOML

    output = testpath/"output.txt"

    with_test_process(bin/"cc-connect", "--config", testpath/"config.toml", [:out, :err] => output.to_s) do
      sleep 1

      assert_match "failed to create agent", output.read
    end
  end
end
