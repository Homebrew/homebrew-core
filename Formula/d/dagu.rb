class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.32.1.tar.gz"
  sha256 "8b7c74578502da6d6f8fc7d323a14e9a2f8d4b002b3f043620779466b13eb2eb"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "5c56b8983e4c9d6a76cc5256d942a3e8db4db547bb60b1965ad34dd98617a31f"
    sha256                               arm64_golden_gate: "a5fe7793d359a72735a8d5ee91b732b47566f83cd503fef5108aa828377eeaa1"
    sha256                               arm64_tahoe:       "bf8337b7c369ee99fdce8b06154703453d415c69dd596fe6d099f503117d3319"
    sha256                               arm64_sequoia:     "6c27b631d0ac766cb79894505f9598c965501317ca7b5110976f37dd5e8fe11a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2fb0fa0b2dbe9bea2d350a806be820a6a39315ba72d2df930afdf4c21b7b4cdd"
    sha256 cellar: :any,                 x86_64_linux:      "cd40c573a43559bfa7592969627be50b7da2800a27821f04d5572e0d51671860"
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
