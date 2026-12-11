class Zrok < Formula
  desc "Geo-scale, next-generation sharing platform built on top of OpenZiti"
  homepage "https://zrok.io"
  url "https://github.com/openziti/zrok/releases/download/v2.0.12/source-v2.0.12.tar.gz"
  sha256 "764ea725f5d9e0e6d4f408b6f979c4946f4f39c91cd1b7ed7168e341eb323cda"
  # The main license is Apache-2.0. ACKNOWLEDGEMENTS.md lists licenses for parts of code
  license all_of: ["Apache-2.0", "BSD-3-Clause", "MIT"]
  head "https://github.com/openziti/zrok.git", branch: "main"

  bottle do
    manifest_sha256 "162f4984b452a1298dd3821c6a6d9e935f5443f4c0e7c9e10086f0d000f226a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1c6f628b2770433b397e001435398a6d431491686d46ddc7f9e2e3b6ccd26313"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cf34445b11e4f4777df7af075feeba1c4c2405cde639781813533e9136be7a96"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4e2caf4057ecc8007a851846949e84e362175f74543f36be02330feb5a92fc19"
    sha256 cellar: :any,                 arm64_linux:       "74d85d570077ceadfe4e22956410d2d5ef2b471c7ec79275f08c297525edd74f"
    sha256 cellar: :any,                 x86_64_linux:      "afe1bb06701c661438f6a8a0abd68fbee13ce2371171585005ff6c770c761fc2"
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
