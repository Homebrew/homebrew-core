class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.28.0.tar.gz"
  sha256 "b5a618000ba972e6d7f346f6bc2ef88bf7d6c4a444f3871d3fb1958c0f1aff81"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "70fbdb6afb6b58a6f6c41be199d099441f7681e9f24e528e74584ee32855e728"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "75e7f38902f7d57cb6a20dc163eee1b861afd4f3f8a9309945b34212b1500ed0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7bae6ca420a44671e5aab29c9b1a4f6c4dfa30d722c88e71ce7cae3ae3c7bf2c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "58124b9f6f5ed02a740c323979b2c85eacf20a13030ed595c720d4ca060be504"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "343dba3e3e94a31c2c1af8c9ad6bdf32c30b773d34530bd1a29e2ce357454c01"
    sha256 cellar: :any,                 x86_64_linux:      "2978fe38969afd03a664dc13574be065b80a1b97cd839b0d489d764a3c3faf14"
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
