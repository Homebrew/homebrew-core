class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.29.4.tar.gz"
  sha256 "029b912bbf6c30d27d1fa4ca39a5441d3750f4842412c57cca75c1e05b33961a"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "f7aa37c841524deb7e45cb497a55ca084c7f996846b984fe50167ea046c7040b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "883e44f6316ef92f6d30fc6e2cc8f33ffecac81e0f77b8a414498be5aba9f3e9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ebd1125e0d6bbe1d55b3518948594d605a8a55f5585a96905e622a5060755a09"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8c8f03b6709de9e840a8350af830a4a6f8f36ace08fa0defc884fa51fac88285"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f9b925321b7f0820b85865603db5a7faf9e85e2de6eb2ceeca92d8bea0ccd48"
    sha256 cellar: :any,                 x86_64_linux:      "a516dcf4b1bace560767a250acb36e8faa8a8f1dd875e9f717d7c594bcb7d4f2"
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
