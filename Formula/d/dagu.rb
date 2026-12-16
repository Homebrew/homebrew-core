class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.30.1.tar.gz"
  sha256 "a213edf522c54572f9f79110f1d11cdcf8a5ba1d7f1e4b7347c6cde16605157b"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "f6d0e4467a4c80cceb7307b9cc99cf1bcb9dd21b6c17a5bb457fb0d753050bf3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "78cdd0a1eb64e8fc918e252fb03c0c37f86b986480f2def2eb55a3ffbcadf2bc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "bf20fa64295abf0278524e73ec863ecd9e9aecf775a10ce6d12d78353c8b82a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "64d4bb36b54691cb945672898c9eabd72a973adbb05d2ba104453b0c0bdc6088"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2b232c978d51caa8d5bb97aaf543e78d2f067ea49b8131a8ca59d2ef37f49298"
    sha256 cellar: :any,                 x86_64_linux:      "75bd454745fc49e399390fd79f629e78442cb8a8a8291d18cd181d12a0075ac4"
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
