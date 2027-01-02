class Hysteria < Formula
  desc "Feature-packed proxy & relay tool optimized for lossy, unstable connections"
  homepage "https://hysteria.network/"
  url "https://github.com/apernet/hysteria/archive/refs/tags/app/v2.14.2.tar.gz"
  sha256 "2f9b2305d9820120b26d81d9af2a77b98aff632be74df6796f8701975a57ed2b"
  license "MIT"
  head "https://github.com/apernet/hysteria.git", branch: "master"

  bottle do
    manifest_sha256 "52f0e825635dd6b2958192c11e64ef6d222994176e79df2eb13bf23e00c83b8e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "46ef20c40679462273eefc82aaa901a18193bc98159b379fc0d41c7a11c2d967"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c648f96498ccb89ddd6d47b9c6ea2fe3635a858ea4660516d05bb0f4f8e5da9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b13889ab8e11f2a858a5a6eb89c7bd034fa5a5da05bf6617a60cc6eda6f557fd"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "546712f17c4e6d2dffa501078e8c05fd8252a7912583e20b4b2c1e228b7f8e9f"
    sha256 cellar: :any,                 x86_64_linux:      "f609924135adb83040a0b5c09b29a1a0385b7f208e6d264897f42ac721cea534"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    pkg = "github.com/apernet/hysteria/app/v2/cmd"
    ldflags = %W[
      -X #{pkg}.appVersion=v#{version}
      -X #{pkg}.appDate=#{time.iso8601}
      -X #{pkg}.appType=release
      -X #{pkg}.appCommit=#{tap.user}
      -X #{pkg}.appPlatform=#{OS.kernel_name.downcase}
      -X #{pkg}.appArch=#{Hardware::CPU.arch}
    ]
    system "go", "build", *std_go_args(ldflags:), "./app"

    generate_completions_from_executable(bin/"hysteria", shell_parameter_format: :cobra)
  end

  service do
    run [opt_bin/"hysteria", "--config", etc/"hysteria/config.yaml"]
    run_type :immediate
    keep_alive true
  end

  test do
    port = free_port
    (testpath/"config.yaml").write <<~YAML
      listen: :#{port}
      acme:
        domains:
          - your.domain.com
        email: your@email.com

      obfs:
        type: salamander
        salamander:
          password: cry_me_a_r1ver
    YAML
    output = shell_output("#{bin}/hysteria server --disable-update-check -c #{testpath}/config.yaml 2>&1", 1)
    assert_match "maintenance	started background certificate maintenance", output

    assert_match version.to_s, shell_output("#{bin}/hysteria version")
  end
end
