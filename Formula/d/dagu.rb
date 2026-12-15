class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.29.2.tar.gz"
  sha256 "4772cca392e946007feb66551468fab57a44d004efe587dec5eb26b7f5659f3b"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "1410d8306fbaa66503fa4df569f8a46b6120bb32533c991ce47b272da176d868"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "20e8ae013ef83e8e26812d0e90438329122ce8335efe6add95aa40c68618942e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8c0720440f3b5450d5875b728d20b77d0b5fee5fcef7edbb6df348998d51d68a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6eef2c940eda0b371ba3a55c356f9256de2d8f896c6aa9c7cc8b2136cfd6992f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78d5c4f80c1e1ec51fe49a6a2083d33c1153a4684fb89dc69376f042b9fbe3cd"
    sha256 cellar: :any,                 x86_64_linux:      "7f14489653b8fd53e66cc33dc89a5a3c785da7e25e537f5c2d4ee5a4981ca7b9"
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
