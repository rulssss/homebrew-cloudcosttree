class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.34/cloudcosttree-darwin-arm64"
      sha256 "58af10148f996a292088df4dab1c8f704b0c026b2c8b858ee8481d405294e4b2"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.34/cloudcosttree-darwin-amd64"
      sha256 "477829c5ed6ea4c7cdedc5fa0868a31642c937a5068343ec433d3aae25903d09"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.34/cloudcosttree-linux-arm64"
      sha256 "a58ab95817e25fde1b8cf45f55ec9bb7eaca1eec4d333f419703b60268678290"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.34/cloudcosttree-linux-amd64"
      sha256 "fe4189f4a5472a78ac5fadac31e6b18e596a2fd4edccbf328357e676f7176779"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.34/prices.json"
    sha256 "ac33cd50e76ae5c48ab3b22e750410505de5abd6c6675002a8ad62e8f1741bed"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
