resource "aws_vpc" "vpc" {
  cidr_block = var.vpc-cidr_block

  tags = {
    name = "${var.project-name}-vpc"
  }
}

resource "aws_subnet" "public" {
  count             = length(var.public_subnet_cidrs)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.public_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.project-name}-public-subnet${count.index + 1}"
  }
}

resource "aws_subnet" "private" {
  count             = length(var.private_subnet_cidrs)
  vpc_id            = aws_vpc.vpc.id
  cidr_block        = var.private_subnet_cidrs[count.index]
  availability_zone = var.azs[count.index]

  tags = {
    Name = "${var.project-name}-private-subnet${count.index + 1}"
  }
}

resource "aws_route_table_association" "public" {
  count          = length(aws_subnet.public)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.route-table.id
}

resource "aws_route_table_association" "private" {
  count          = length(aws_subnet.private)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private-route-table.id
}


resource "aws_internet_gateway" "internet-gw" {
  vpc_id = aws_vpc.vpc.id

  tags = {
    name = "${var.project-name}-igw"
  }
}

resource "aws_route_table" "route-table" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block = var.rt-cidr_block
    gateway_id = aws_internet_gateway.internet-gw.id
  }

  tags = {
    name = "${var.project-name}-rt"
  }
}


resource "aws_eip" "nat-eip" {
  domain = "vpc"

  tags = {
    Name = "${var.project-name}-nat-eip"
  }
}

resource "aws_eip" "nat2-eip" {
  domain = "vpc"

  tags = {
    Name = "${var.project-name}-nat2-eip"
  }
}

resource "aws_nat_gateway" "nat-gw" {
  allocation_id = aws_eip.nat-eip.id
  subnet_id     = aws_subnet.public[0].id

  tags = {
    Name = "${var.project-name}-nat"
  }

  depends_on = [aws_internet_gateway.internet-gw]
}

resource "aws_nat_gateway" "nat-gw2" {
  allocation_id = aws_eip.nat2-eip.id
  subnet_id     = aws_subnet.public[1].id

  tags = {
    Name = "${var.project-name}-nat2"
  }

  depends_on = [aws_internet_gateway.internet-gw]
}


resource "aws_route_table" "private-route-table" {
  vpc_id = aws_vpc.vpc.id

  route {
    cidr_block     = var.rt-cidr_block
    nat_gateway_id = aws_nat_gateway.nat-gw.id
  }

  tags = {
    Name = "${var.project-name}-private-rt"
  }
}



