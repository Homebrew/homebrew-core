class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.29.1.tar.gz"
  sha256 "d7def9092b10972b28daa981e7b29e619f8e3da63492e4cedac7298bb09677b1"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "3e1cc886327d62f8cca360be377b6f970e02d551d9f11917357d5ab9785648da"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2528cacb65635f359f39a409bca133b03cc552be086578368eda839200efa6de"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91e5ddfc961a1da33196133c82cd235c306ba9c3a153cb103995a759391c7d8e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4326ae4c58af16d2b79754fd6b789e7555372c8d6b41629f27580a48ec5a1f6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2873f477321a64f271f49766335cfff6a26a443b393f33aee871890b59105835"
    sha256 cellar: :any,                 x86_64_linux:      "6ae713a607a92d412e878174416a3336526a7d480f7b12ef7bf96975399e3b4e"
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
