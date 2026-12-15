class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.29.3.tar.gz"
  sha256 "5f7bd6e23e607b0cbcbc2fb2d17173dfdadc109e5805de22bdce65b7afc7d1af"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "2f9656eaa976aef178e11109bf125abc1a921dbe8850efa0762ae5edd6c71b02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "74fbb6dc7e624fec541b6d040f0bbe5b19a908f7a9da595fdb4da0bbc6019be0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4388440993c149ae83ce715b6aa9141de96b8e3c907d4780c2257765db61f8c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "788fef056d961fe37bf25408ccf37e4f2aa2c5239f7cfaae24361a8482430c93"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44574bc03ac4156098cf4a39dc0ec5c81aae1bd7e1d359e154d4b7269c873a97"
    sha256 cellar: :any,                 x86_64_linux:      "58077da8f3c3eb749182af86eea65a0d623aa7063f8084c7940a5e6191f88579"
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
