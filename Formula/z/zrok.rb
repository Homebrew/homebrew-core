class Zrok < Formula
  desc "Geo-scale, next-generation sharing platform built on top of OpenZiti"
  homepage "https://zrok.io"
  url "https://github.com/openziti/zrok/releases/download/v2.0.13/source-v2.0.13.tar.gz"
  sha256 "15b4725821a7e8b78a673766dcc8b13ef4179d2255418d855fcd151345abaac0"
  # The main license is Apache-2.0. ACKNOWLEDGEMENTS.md lists licenses for parts of code
  license all_of: ["Apache-2.0", "BSD-3-Clause", "MIT"]
  head "https://github.com/openziti/zrok.git", branch: "main"

  bottle do
    manifest_sha256 "069548e71f7e6e408282551dd26ddf4c342bb4e3955735e23fd5a8e818024002"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5977b1a966b215263d2af9dfa55220c2b9ad2e8153531d4a0d5ce62975a1ff7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5df490e5e4ae681b216e0a9a983c5a0a4b8cccb82e7dfb527709c97e711a0669"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ebff266bd10d0332dcae695e1de0f88357cc331801e864934621c64c5b3ce656"
    sha256 cellar: :any,                 arm64_linux:       "ed15598f44b997ce45f6bfac66eb6d27472bd93b09794586b51ee06a3775bd5f"
    sha256 cellar: :any,                 x86_64_linux:      "9519d8f0496b18b5e88c1d4cca16a2238234121a01c746c93a6f6bb8e2e68a65"
  end

  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def ui_dirs = ["ui", "agent/agentUi"]

  def fetch
    ui_dirs.each do |ui_dir|
      cd ui_dir do
        system "npm", "install", *std_npm_args(prefix: false)
      end
    end
    system "go", "mod", "download"
  end

  def install
    ui_dirs.each do |ui_dir|
      cd ui_dir do
        system "npm", "run", "build"
      end
    end

    # Workaround to avoid patchelf corruption when cgo is required (for go-sqlite3)
    if OS.linux? && Hardware::CPU.arm64?
      ENV["CGO_ENABLED"] = "1"
      ENV["GO_EXTLINK_ENABLED"] = "1"
      ENV.append "GOFLAGS", "-buildmode=pie"
    end

    ldflags = %W[
      -X github.com/openziti/zrok/v2/build.Version=v#{version}
      -X github.com/openziti/zrok/v2/build.Hash=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/zrok2"

    generate_completions_from_executable(bin/"zrok", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"ctrl.yml").write <<~YAML
      v: 4
      maintenance:
        registration:
          expiration_timeout:           24h
          check_frequency:              1h
          batch_limit:                  500
        reset_password:
          expiration_timeout:           15m
          check_frequency:              15m
          batch_limit:                  500
    YAML

    version_output = shell_output("#{bin}/zrok version")
    assert_match(/\bv#{version}\b/, version_output)
    assert_match(/[[a-f0-9]{40}]/, version_output)

    status_output = shell_output("#{bin}/zrok controller validate #{testpath}/ctrl.yml 2>&1")
    assert_match(/expiration_timeout\s+:\s+24h0m0s/, status_output)
  end
end
