resource "aws_vpc" "this" {
    cidr_block = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
      tags = merge(
    var.tags,
    {
      Name = "${var.tags["Project"]}-vpc"
    }
  )
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

      tags = merge(
        var.tags,
        {
            Name = "${var.tags["Project"]}-igw"
        }
    )
}


resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.this.id
  count             = length(var.availability_zones)
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  map_public_ip_on_launch = true

  tags = merge(
    var.tags,
    {
      Name                     = "${var.tags["Project"]}-public-${var.availability_zones[count.index]}"
    }
  )
}

resource "aws_route_table" "public" {
  count  = length(var.availability_zones)
  vpc_id = aws_vpc.this.id

  
  tags = merge(
    var.tags,
    {
      Name = "${var.tags["Project"]}-public-rt-${var.availability_zones[count.index]}"
    }
  ) 
}

resource "aws_route" "public_internet" {
    count = length(var.availability_zones)

  route_table_id         = aws_route_table.public[count.index].id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
count = length(var.availability_zones)
  subnet_id = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public[count.index].id
}

resource "aws_subnet" "private" {
  count             = length(var.availability_zones)
  vpc_id            = aws_vpc.this.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]

  tags = merge(
    var.tags,
    {
      Name = "${var.tags["Project"]}-private-${var.availability_zones[count.index]}"
    }
  )
}

resource "aws_route_table" "private" {
  count  = length(var.availability_zones)
  vpc_id = aws_vpc.this.id


  tags = merge(
    var.tags,
    {
      Name = "${var.tags["Project"]}-private-rt-${var.availability_zones[count.index]}"
    }
  )
}

resource "aws_route_table_association" "private" {
  count          = length(var.availability_zones)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[count.index].id
}