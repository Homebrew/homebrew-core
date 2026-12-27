class Chronograf < Formula
  desc "Open source monitoring and visualization UI for the TICK stack"
  homepage "https://docs.influxdata.com/chronograf/latest/"
  url "https://github.com/influxdata/chronograf/archive/refs/tags/1.11.9.tar.gz"
  sha256 "780b87c448bd7be9cd99344257ebb7df2351a1b0e4cee77812eb9a6cc6e5a9c7"
  license "AGPL-3.0-or-later"
  head "https://github.com/influxdata/chronograf.git", branch: "master"

  bottle do
    manifest_sha256 "5114ebbaff8f395841115dada8ad65721e861ba04c28ac3441510aec93219b96"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7bb96919434757304dd8fc9c2daa30d371e5ca96197ed368af659b17f0870604"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "75e80c4c6f406d4f12d170310f4eb6c629154b45de557900e0246d0961277ce8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d3b0a33ca91e2947cbcfb6ff9fa154b883f7a732cd5a64f7a448c2dc04746246"
    sha256 cellar: :any,                 arm64_linux:       "f889c8f2370f1b62f88646fefd5a3581f8002ae024a8a503e4ad88e554d7ab8f"
    sha256 cellar: :any,                 x86_64_linux:      "73300793d007264c2dedbf9b359433d6b32b14f4a520d8b1158603e627680a0e"
  end

  depends_on "go" => :build
  depends_on "node" => :build
  depends_on "pkg-config-wrapper" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "yarn" => :build
  depends_on "influxdb"
  depends_on "kapacitor"

  on_macos do
    depends_on "llvm" => :build
  end

  allow_network_access! :test

  def fetch
    gopath = Utils.safe_popen_read("go", "env", "GOPATH").strip
    flux_version = File.read("go.mod")[%r{influxdata/flux v(\d+(?:\.\d+)+)}, 1]
    libflux_manifest = "#{gopath}/pkg/mod/github.com/influxdata/flux@v#{flux_version}/libflux/Cargo.toml"

    system "go", "mod", "download"
    system "cargo", "fetch", *std_cargo_fetch_args, "--manifest-path", libflux_manifest
    system "yarn", "--cwd=ui", "install", "--immutable", "--ignore-scripts"
  end

  def install
    ENV["PKG_CONFIG"] = formula_opt_bin("pkg-config-wrapper")/"pkg-config-wrapper"
    ENV["OBJCOPY"] = formula_opt_bin("llvm")/"llvm-objcopy" if OS.mac?
    ENV["CGO_ENABLED"] = "1" if OS.linux?

    system "yarn", "--cwd=ui", "build", "--no-cache"
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/chronograf"
    system "go", "build", *std_go_args(ldflags: :goreleaser, output: bin/"chronoctl"), "./cmd/chronoctl"
  end

  service do
    run opt_bin/"chronograf"
    keep_alive true
    error_log_path var/"log/chronograf.log"
    log_path var/"log/chronograf.log"
    working_dir var
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/chronograf --version")

    port = free_port
    with_test_process(bin/"chronograf", "--port=#{port}") do
      output = shell_output("curl -s --retry 5 --retry-connrefused 0.0.0.0:#{port}/chronograf/v1/")
      assert_match "/chronograf/v1/layouts", output
    end
  end
end
