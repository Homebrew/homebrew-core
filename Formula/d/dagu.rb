class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.32.2.tar.gz"
  sha256 "a738a9f0e15c599a78b175066bb48c0dfb42172a22e84bca284aea7c60cf9042"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "b1b51375921598871a5d9df7ce18acaeb2d7ef9be3330d5a4db107cd6a378788"
    sha256                               arm64_golden_gate: "e70c11344c6aa549879f774a1bf009c08c4c589a069da1d7abe1ce4f774c9343"
    sha256                               arm64_tahoe:       "57dd30ded40541f7d2a30dd43fc97bf52c3a9a613f78774d73130dcec871d248"
    sha256                               arm64_sequoia:     "ae6038811a7b7d8dd968adb1747aa1d3a851c3f2e2add42272a47d94aca6d895"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "da63bb92c5c011d791c431539e5e65dd8df0d169777d223eb947f0f85687fbf2"
    sha256 cellar: :any,                 x86_64_linux:      "59044ae2c886f578e7f2b3fb50860d7367edeec664ff0cb8189dacdf9b9889d1"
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
