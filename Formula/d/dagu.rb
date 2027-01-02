class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.32.3.tar.gz"
  sha256 "991971d737ee58e2a9c6df666ce0a238bca49292f0cd8a06e3251ba33ddcf49d"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "361dcfed0c82de8f2b7a9a21b9301e4986800f05510e9ab4c3537e5d262dd9a7"
    sha256                               arm64_golden_gate: "0e2e8f2f2a19960b01c21672213dcba2fc69ff7809b9ed289482cb2f68682b35"
    sha256                               arm64_tahoe:       "5b0eb95fa17c139462def6bfaf0909ee507e4a3ad22c27d3b4148e85b16704be"
    sha256                               arm64_sequoia:     "ce10be7b187bfa25e589d20e95d1694886aa756f1b54947f3446526523b43f03"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "fcefd8dfcee7725400bd19b282025cbd0855320709f0a6642d5ac086ce321e5e"
    sha256 cellar: :any,                 x86_64_linux:      "add7f8de8e8e4ab12df919bd39f1f221266528395961424add078064e369d9ec"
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
