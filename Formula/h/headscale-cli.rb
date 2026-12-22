class HeadscaleCli < Formula
  desc "CLI for headscale, an open-source implementation of the Tailscale control server"
  homepage "https://github.com/juanfont/headscale"
  url "https://github.com/juanfont/headscale/archive/refs/tags/v0.29.9.tar.gz"
  sha256 "da22d4b2abaa40290de89de672dd390435cc919febe5e64f72b64b341e2bfe2e"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e2a40eb5795a3cbb593a9e7120fca2840c6b77316c9593e6bd142579b6b71674"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f97a0cb1bfae61e9f42319191da0583973f4be47f56fa988043ab83fd54c61e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e8b2817c4d1f4c23bb750d8377e37dc5883105ced141299f3e64ec4738eef526"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ab5ad35485c0801535bf5bcd9c97d82ce75f2c66ee801dad07be990f0dc79ce5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8f7ad41310475ee8bfa01943a9d3cce53d5343ab420d0c891bf9f0cf4bac206f"
    sha256 cellar: :any,                 x86_64_linux:      "b06670e07a22a7f6644d48baf0fdf660cddc931ff9a4a87c2f1b8edfd91e374b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"headscale"), "./cmd/headscale"

    generate_completions_from_executable(bin/"headscale", shell_parameter_format: :cobra)
  end

  test do
    (testpath/"config.yaml").write <<~YAML
      server_url: http://127.0.0.1:8080
      listen_addr: 127.0.0.1:8080
      grpc_listen_addr: 127.0.0.1:50443
      noise:
        private_key_path: #{testpath}/noise_private.key
      prefixes:
        v4: 100.64.0.0/10
      dns:
        magic_dns: true
        override_local_dns: true
        base_domain: example.com
        nameservers:
          global:
            - 1.1.1.1
            - 1.0.0.1
      database:
        type: sqlite
        sqlite:
          path: #{testpath}/db.sqlite
    YAML

    output = shell_output("#{bin}/headscale configtest --config #{testpath}/config.yaml 2>&1")
    assert_match "no private key file at path, creating...", output

    assert_path_exists testpath/"noise_private.key"
  end
end
