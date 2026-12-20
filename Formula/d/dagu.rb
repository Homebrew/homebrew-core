class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.31.1.tar.gz"
  sha256 "879b5f9071f43a15d10379f5ebe65df3ecde88fd220ab92b49d2a81538c715e1"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "046e226834b145fe0c4af4f40bbac58687eb53e8a6896179092b80c746646103"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ab5c23c730b6f70f1cc1a63e176332d891eeae3fb9cb58eeaa219033cad3d73"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1bd22e62e8dacb903356ceee7b2331b0e0dd15fd680e504356040038b3959911"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "53a55d27e4dceecdc6d89f36126b068d7dc005a66007fb5afb3c39243cb70881"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "6c31588129658d65ff3d3c22fd562a6ba2bd557516473ff9e7b5c538059b0ece"
    sha256 cellar: :any,                 x86_64_linux:      "cb4692bebfd01901d9beb0d8e596fc59e502a177757134c7dd9ff539c10ed419"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pnpm" => :build

  allow_network_access! :test

  def fetch
    system "pnpm", "with", "current", "--dir", "ui", "fetch", "--ignore-scripts"
    system "go", "mod", "download"
  end

  def install
    system "pnpm", "--offline", "with", "current", "--dir", "ui", "install", "--frozen-lockfile", "--ignore-scripts"
    system "pnpm", "with", "current", "--dir", "ui", "run", "build"
    (buildpath/"internal/service/frontend/assets").install (buildpath/"ui/dist").children

    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}"), "./cmd"
    generate_completions_from_executable(bin/"dagu", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"dagu", "start-all"]
    keep_alive true
    environment_variables PATH: std_service_path_env
    error_log_path var/"log/dagu.log"
    log_path var/"log/dagu.log"
    working_dir var
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dagu version 2>&1")

    (testpath/"hello.yaml").write <<~YAML
      steps:
        - name: hello
          command: echo "Hello from Dagu!"

        - name: world
          command: echo "Running step 2"
    YAML

    system bin/"dagu", "start", "hello.yaml"
    shell_output = shell_output("#{bin}/dagu status hello.yaml")
    assert_match "Result: Succeeded", shell_output
  end
end
