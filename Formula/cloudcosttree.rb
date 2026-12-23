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
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.48/cloudcosttree-darwin-arm64"
      sha256 "0b9ba7455aae3b9d38467ce917a44d5f7a39dd881600bb2e6c4c96a5663d80c5"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.48/cloudcosttree-darwin-amd64"
      sha256 "cad30d2023f9d72ab47c32a748e38380da75fca0cfdabb2f1ad4a12fcd819c8a"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.48/cloudcosttree-linux-arm64"
      sha256 "dffaa5cc0a38a02838d2a8b1896404e74eb03561962699e82204f9879ed81459"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.48/cloudcosttree-linux-amd64"
      sha256 "2f112e2442903bc5b1da07c266052d9ae81afdf8c962fb4aede0d1b41f347b59"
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
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.48/prices.json"
    sha256 "50cfe6fffec0652d5b49ba9ddb93ab333ac8217e50322d41bb44c19e239714b9"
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
