class Dagu < Formula
  desc "Lightweight and powerful workflow engine"
  homepage "https://dagu.sh"
  url "https://github.com/dagucloud/dagu/archive/refs/tags/v2.28.1.tar.gz"
  sha256 "af0d4342b484550e6a2d0a4fcc99dc4c0a15757575b71ef23d5d52189901de0e"
  license "GPL-3.0-only"
  head "https://github.com/dagucloud/dagu.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "47b73db651fb1dbf465c10eedfcf860258798e5636fc370160af0445b67a7815"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2ce18467fdd9e778eb411f7432364511c165fdf44d66e702b1ae7018ee806514"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf26639488c390ff54632867356f8dd615133c3af0fd635648a8391b53f74036"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d78b4e4c3417b676baf443c17f93610480a5eab1d8ddd75d5e7808d0bdfd113b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3aa317e8fc410f367b4a29a4bee8e3da3227c4cab548eb42d0c7e5a17aeb0352"
    sha256 cellar: :any,                 x86_64_linux:      "c003f36f65748ad7ead855dd9fa3597ce5bfa8663096789cf26e4d838e2cb09a"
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
