class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.28.1.tar.gz"
  sha256 "af0d4342b484550e6a2d0a4fcc99dc4c0a15757575b71ef23d5d52189901de0e"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    manifest_sha256 "dcd7d37ed8b279bd23d99b292929283d8fd99bdba9739c2a9733f6be173d352f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "941735cf5ba102be66b5090a5d819929b206842d819c5c6df2d5d2539e01fd4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2af591263fbb9a49785e65e0e6d79226a9b0cf643290179c1440aaff4e143818"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "acdc1afac8fd38365f2a520217507f45123a2b2909a9d4c388ee4477d86afff9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "70a5e827c6126cec0e469ef3597713fc86266e3002597fec5f2097a81f2f7bda"
    sha256 cellar: :any,                 x86_64_linux:      "3d74f62356c90852b615107ef54cc479d19565d00397bbcd553653d02dc7831a"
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
