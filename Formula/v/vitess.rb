class Vitess < Formula
  desc "Database clustering system for horizontal scaling of MySQL"
  homepage "https://vitess.io"
  url "https://github.com/vitessio/vitess/archive/refs/tags/v24.0.6.tar.gz"
  sha256 "8f56ef4b9985256b19fae34a2533a11353971fc571eb446acec9f0af806fbcca"
  license "Apache-2.0"
  head "https://github.com/vitessio/vitess.git", branch: "main"

  bottle do
    manifest_sha256 "74003548176bfd22a773b6c0fd695e8c4434feabbb157cd7dd610e000149864a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d21b2536f12dfae3c65e7e02eb97f7dc3019b08c8d1aa00c6e8f80277033d84b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d21b2536f12dfae3c65e7e02eb97f7dc3019b08c8d1aa00c6e8f80277033d84b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d21b2536f12dfae3c65e7e02eb97f7dc3019b08c8d1aa00c6e8f80277033d84b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "40bfc8f0c2d678cda8a9a6d91d930b1cafb77bc691177ace4740aa3294e27be7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "81d81b2da0a72ad85e4b86cb0644fe4e17daa79ae90aac3081fd32624f7cba44"
  end

  depends_on "go" => :build
  depends_on "etcd"

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    bin.mkpath
    ldflags = %W[
      -X vitess.io/vitess/go/vt/servenv.buildUser=#{tap.user}
      -X "vitess.io/vitess/go/vt/servenv.buildTime=#{time.strftime("%a %b %e %H:%M:%S %Z %Y")}"
    ]
    system "go", "build", *std_go_args(ldflags:), "-o", bin, "./go/cmd/..."
    pkgshare.install "examples"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vtctl --version")

    ENV["ETCDCTL_API"] = "3"
    etcd_server = "localhost:#{free_port}"
    peer_port = free_port
    cell = "testcell"

    spawn formula_opt_bin("etcd")/"etcd",
          "--name=vitess_test",
          "--data-dir=#{testpath}/etcd",
          "--listen-client-urls=http://#{etcd_server}",
          "--advertise-client-urls=http://#{etcd_server}",
          "--listen-peer-urls=http://localhost:#{peer_port}",
          "--initial-advertise-peer-urls=http://localhost:#{peer_port}",
          "--initial-cluster=vitess_test=http://localhost:#{peer_port}",
          "--auto-compaction-retention=1"

    sleep 3

    # Test etcd is responding before continuing
    system formula_opt_bin("etcd")/"etcdctl", "--endpoints", "http://#{etcd_server}", "endpoint", "health"

    # Create necessary directory structure using etcd v3 API
    system formula_opt_bin("etcd")/"etcdctl", "--endpoints", "http://#{etcd_server}",
           "put", "/vitess/global", ""

    system formula_opt_bin("etcd")/"etcdctl", "--endpoints", "http://#{etcd_server}",
           "put", "/vitess/#{cell}", ""

    # Run vtctl with etcd2 implementation but using etcd v3 API
    spawn bin/"vtctl", "--topo_implementation", "etcd2",
                       "--topo_global_server_address", etcd_server,
                       "--topo_global_root", testpath/"global",
                       "VtctldCommand", "AddCellInfo",
                       "--root", testpath/cell,
                       "--server-address", etcd_server,
                       cell
    sleep 1

    port = free_port
    spawn bin/"vtgate", "--topo_implementation", "etcd2",
                        "--topo_global_server_address", etcd_server,
                        "--topo_global_root", testpath/"global",
                        "--tablet_types_to_wait", "PRIMARY,REPLICA",
                        "--cell", cell,
                        "--cells_to_watch", cell,
                        "--port", port.to_s
    sleep 8

    output = shell_output("curl -s localhost:#{port}/debug/health")
    assert_equal "ok", output
  end
end
