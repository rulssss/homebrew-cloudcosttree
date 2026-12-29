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
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.51/cloudcosttree-darwin-arm64"
      sha256 "0625c084c8fdcf8d734b1b3f31ebab48f76b5851b2a384695c7685525636f1ed"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.51/cloudcosttree-darwin-amd64"
      sha256 "b117c61433eeb72d3e2817f22ece1d3111010694b2477707318885f60ec5593d"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.51/cloudcosttree-linux-arm64"
      sha256 "964d3cd3cfd699be1d87ba5a645d6683aa2415b93999f60cbbc7966cfb4a53a1"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.51/cloudcosttree-linux-amd64"
      sha256 "e0468485ea5856faa485caaec035289098f2cfa8d927c84380a8089eec1a29ad"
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
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.51/prices.json"
    sha256 "11a5b8fcb2986ea564ff05b339e37272c25eef8530a9d8009db1e8fbcbebcbc9"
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
