class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.29.1.tar.gz"
  sha256 "d7def9092b10972b28daa981e7b29e619f8e3da63492e4cedac7298bb09677b1"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "da0eb652e877b57509725297fdd7dd35681e4f735206accdc417144bfb30c0ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79d6d0348c74e1602d8a2211b875d29bc708e109be5d7a581e5429d406d20d7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e1da717bf6c9ba880291479a333dbe2b724614854a8a65a0d7b6867f86a3ec4c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "57320dab1e207ded99ea72e7da8d0d38bd4c4843753368b0369366e92fe45078"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4893a75596dae8e88a57fda24ed7e015ff18bf4d794b037a3832a9245b723d79"
    sha256 cellar: :any,                 x86_64_linux:      "c508116deee0e60dbe810f5cae835ee48d847c0516ea9579eabace7341388b2e"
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
