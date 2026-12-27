class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.32.0.tar.gz"
  sha256 "bee035ee4e6e47c25929477ccf8c8c9fbf3e547970b9e6a3044f2919c5775af3"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "046bdf99ef2bee25c922446e423c58e8923b4acae2b5a0427c495df853518d26"
    sha256                               arm64_golden_gate: "a685ef6932dc4dfffba88f81924d04acd1b13ae54aff84da0026fa7128e62b74"
    sha256                               arm64_tahoe:       "e6d9092adaf15012f76c99767927722da3bd02c773e2d8720767c82a97d5802d"
    sha256                               arm64_sequoia:     "1d216ac77d3a75064dc5fde4b3e764046c37d2effe35b382b218c53c2e144746"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2dfd566f86e7cada50152921154b0a19849769bb52150816fe37f07e14421c03"
    sha256 cellar: :any,                 x86_64_linux:      "5140809273129642babc57f18dafa483d9eb610644e8c86ed5717e179bc9d5a7"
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
