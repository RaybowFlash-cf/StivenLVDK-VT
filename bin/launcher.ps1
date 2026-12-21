# StivenLVDK Launcher (antes StivenLarp) - escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.
# Aberto por "StivenLVDK Launcher.exe". Escreve so: data\7952987A\settings.ini (frame_generator e
# frame_generation), bin\sm86\dlssg_sm86.ini (Preset) e bin\launcher.json (ultimas escolhas).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
# v4.0: nome proprio na barra de tarefas (icone do StivenLVDK no lugar do icone do PowerShell). Se falhar, so o icone muda
try { $null = [Reflection.Assembly]::UnsafeLoadFrom((Join-Path (Split-Path -Parent $PSScriptRoot) 'StivenLVDK Launcher.exe')).GetType('StivenLVDKLauncher').GetMethod('UseAppId').Invoke($null, $null) } catch { }
$ErrorActionPreference = 'Stop'
$bin  = $PSScriptRoot
$here = Split-Path -Parent $bin
$settingsIni = Join-Path $here 'data\7952987A\settings.ini'
$sm86Ini     = Join-Path $bin 'sm86\dlssg_sm86.ini'
$stateFile   = Join-Path $bin 'launcher.json'
$appVersion  = '4.0'   # versao deste pacote: suba a cada Release (tag vX.Y no GitHub)
$env:STIVENLVDK_VERSAO = ($appVersion -split ' ')[0]   # o F10 mostra esta versao ao lado do titulo
$releasesUrl = 'https://github.com/Stiven0101/StivenLVDK/releases/latest'
$discordUrl = 'https://discord.gg/ABzZbmVeUZ'   # ETAPA 98: convite que nao expira

$state = @{ console = 'S'; mode = 'dlss'; mult = '4x'; preset = 'A' }
$stateSaved = Test-Path $stateFile
if ($stateSaved) {
    try { (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value } } catch {}
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="StivenLVDK" Width="1180" Height="740" WindowStartupLocation="CenterScreen"
        WindowStyle="None" ResizeMode="CanMinimize" Background="#080307" BorderBrush="#7A1552" BorderThickness="1" UseLayoutRounding="True"
        FontFamily="Segoe UI" Foreground="#F2F2F5">
  <!-- ETAPA 40: visual no estilo do launcher do VODKA (trilho lateral, cabecalho de pagina, cartoes planos,
       barra de acao embaixo), nas cores do StivenLVDK. As opcoes e as recomendacoes sao as mesmas de antes. -->
  <Window.Resources>
    <SolidColorBrush x:Key="Pink" Color="#FF1FA2"/>
    <SolidColorBrush x:Key="PinkSoft" Color="#FF8AD2"/>
    <SolidColorBrush x:Key="Bg" Color="#080307"/>
    <SolidColorBrush x:Key="Elev" Color="#14080F"/>
    <SolidColorBrush x:Key="Card" Color="#14080F"/>
    <SolidColorBrush x:Key="Line" Color="#3A1A2C"/>
    <SolidColorBrush x:Key="Muted" Color="#BDA9B6"/>
    <SolidColorBrush x:Key="Subtle" Color="#A08A98"/>

    <Style x:Key="CardOption" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Margin" Value="0,0,10,10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="#1B0B15" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="14,11">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#7A1552"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#FF1FA2"/>
                <Setter TargetName="b" Property="Background" Value="#2E0A20"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.35"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Pill" TargetType="RadioButton" BasedOn="{StaticResource CardOption}">
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="MinWidth" Value="56"/>
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 104: chave Ligada / Desligada da geracao de quadros -->
    <Style x:Key="Switch" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#BDA9B6"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="Transparent" CornerRadius="5" Padding="12,4">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#F2F2F5"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="#FF1FA2"/>
                <Setter Property="Foreground" Value="#080307"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <!-- v4.0: abas no topo, botoes em grupo e links do rodape -->
    <Style x:Key="Nav" TargetType="RadioButton">
      <Setter Property="Cursor" Value="Hand"/><Setter Property="Foreground" Value="#CDBAC6"/><Setter Property="Margin" Value="0,0,26,0"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
        <Grid Background="Transparent"><ContentPresenter Margin="0,4,0,11"/><Border x:Name="bar" Height="3" CornerRadius="1.5" VerticalAlignment="Bottom" Background="#FF1FA2" Visibility="Hidden"/></Grid>
        <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter Property="Foreground" Value="#FF8AD2"/></Trigger>
        <Trigger Property="IsChecked" Value="True"><Setter TargetName="bar" Property="Visibility" Value="Visible"/><Setter Property="Foreground" Value="#FFFFFF"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="Seg" TargetType="RadioButton">
      <Setter Property="Cursor" Value="Hand"/><Setter Property="Foreground" Value="#EBDCE6"/><Setter Property="FontSize" Value="13.5"/><Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="RadioButton">
        <Border x:Name="b" Background="Transparent" CornerRadius="6" Padding="6,8"><ContentPresenter HorizontalAlignment="Center"/></Border>
        <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#33FF1FA2"/></Trigger>
        <Trigger Property="IsChecked" Value="True"><Setter TargetName="b" Property="Background"><Setter.Value><LinearGradientBrush EndPoint="1,1"><GradientStop Color="#FF8AD2"/><GradientStop Color="#FF1FA2" Offset="1"/></LinearGradientBrush></Setter.Value></Setter><Setter Property="Foreground" Value="#1B0313"/></Trigger>
        <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.35"/></Trigger></ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="LinkBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/><Setter Property="FontSize" Value="13"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button"><Border x:Name="b" Background="Transparent" Padding="0,6" BorderThickness="0,0,0,1" BorderBrush="Transparent"><ContentPresenter/></Border>
        <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#FF1FA2"/></Trigger></ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>

    <Style x:Key="Section" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Subtle}"/>
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,2,0,10"/>
    </Style>
    <Style x:Key="Title" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
      <Setter Property="Margin" Value="0,3,0,0"/>
    </Style>
    <Style x:Key="Panel" TargetType="Border">
      <Setter Property="Background" Value="{StaticResource Elev}"/>
      <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="10"/>
      <Setter Property="Padding" Value="18,16,8,8"/>
      <Setter Property="Margin" Value="0,0,0,14"/>
    </Style>
    <Style x:Key="Badge" TargetType="Border">
      <Setter Property="Background" Value="#FF1FA2"/>
      <Setter Property="CornerRadius" Value="5"/>
      <Setter Property="Padding" Value="6,1"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 72: barrinha rosa de rolagem (Jogar e Correcoes realizadas); a rodinha do mouse continua rolando -->
    <Style x:Key="PinkBar" TargetType="ScrollBar">
      <Setter Property="Width" Value="6"/>
      <Setter Property="MinWidth" Value="6"/>
      <Setter Property="Margin" Value="0,6,6,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Border Background="#22FF2E88" CornerRadius="3">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border x:Name="T" Background="#FF1FA2" CornerRadius="3" MinHeight="40"/>
                        <ControlTemplate.Triggers>
                          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="T" Property="Background" Value="#FF8AD2"/></Trigger>
                          <Trigger Property="IsDragging" Value="True"><Setter TargetName="T" Property="Background" Value="#FF8AD2"/></Trigger>
                        </ControlTemplate.Triggers>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#1B0B15" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="14,9">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#FF1FA2"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="WinBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#BDA9B6"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="Transparent" Width="46" Height="34">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#2E0A20"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <!-- v4.0: animacoes. O estado parado e o do desenho: sem elas a tela fica igual -->
    <Storyboard x:Key="Nascer">
      <DoubleAnimation Storyboard.TargetName="SolMove" Storyboard.TargetProperty="Y" From="330" To="0" Duration="0:0:1.5" ><DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseOut"/></DoubleAnimation.EasingFunction></DoubleAnimation>
      <DoubleAnimation Storyboard.TargetName="Brilho" Storyboard.TargetProperty="Opacity" From="0" To="1" Duration="0:0:1.8" /><DoubleAnimationUsingKeyFrames Storyboard.TargetName="Lights" Storyboard.TargetProperty="Opacity"><DiscreteDoubleKeyFrame KeyTime="0:0:0" Value="0"/><LinearDoubleKeyFrame KeyTime="0:0:0.7" Value="0"/><LinearDoubleKeyFrame KeyTime="0:0:1.9" Value="0.75"/></DoubleAnimationUsingKeyFrames>
      <DoubleAnimationUsingKeyFrames Storyboard.TargetName="RefA" Storyboard.TargetProperty="Opacity"><DiscreteDoubleKeyFrame KeyTime="0:0:0" Value="0"/><LinearDoubleKeyFrame KeyTime="0:0:0.3" Value="0"/><LinearDoubleKeyFrame KeyTime="0:0:1.6" Value="1"/></DoubleAnimationUsingKeyFrames>
      <DoubleAnimation Storyboard.TargetName="LogoImg" Storyboard.TargetProperty="Opacity" From="0" To="1" Duration="0:0:0.9" />
    </Storyboard>
    <Storyboard x:Key="Agua" RepeatBehavior="Forever" AutoReverse="True" Timeline.DesiredFrameRate="20">
      <DoubleAnimation Storyboard.TargetName="RefB" Storyboard.TargetProperty="Opacity" From="1" To="0.35" Duration="0:0:2.6" /><DoubleAnimation Storyboard.TargetName="RefMove" Storyboard.TargetProperty="X" From="-5" To="6" Duration="0:0:2.6" />
    </Storyboard>
    <Storyboard x:Key="Por">
      <DoubleAnimation Storyboard.TargetName="SolMove" Storyboard.TargetProperty="Y" To="340" Duration="0:0:0.9" ><DoubleAnimation.EasingFunction><CubicEase EasingMode="EaseIn"/></DoubleAnimation.EasingFunction></DoubleAnimation>
      <DoubleAnimation Storyboard.TargetName="Brilho" Storyboard.TargetProperty="Opacity" To="0.15" Duration="0:0:0.9" /><DoubleAnimation Storyboard.TargetName="RefA" Storyboard.TargetProperty="Opacity" To="0.1" Duration="0:0:0.9" />
    </Storyboard>
  </Window.Resources>

  <Grid ClipToBounds="True">
    <!-- cena: desenhada por codigo (nenhuma imagem de terceiros) -->
    <Canvas IsHitTestVisible="False"><Canvas.CacheMode><BitmapCache/></Canvas.CacheMode><Rectangle Width="1180" Height="452"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#050206" Offset="0"/><GradientStop Color="#16040F" Offset="0.34"/><GradientStop Color="#4A0733" Offset="0.64"/><GradientStop Color="#B80C75" Offset="0.88"/><GradientStop Color="#FF4FB8" Offset="1"/></LinearGradientBrush></Rectangle.Fill></Rectangle>
<Rectangle Canvas.Left="341.3" Canvas.Top="0" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="388.6" Canvas.Top="167.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="807.7" Canvas.Top="173.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="441.6" Canvas.Top="187.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="807" Canvas.Top="160.6" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="144.9" Canvas.Top="212.2" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="759.6" Canvas.Top="212.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="439.3" Canvas.Top="209.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="180" Canvas.Top="192.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1106" Canvas.Top="98.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="69.2" Canvas.Top="167.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="497.3" Canvas.Top="128.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="431.2" Canvas.Top="209.1" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="607.5" Canvas.Top="152.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="430.1" Canvas.Top="93.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="724.6" Canvas.Top="76.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1018.4" Canvas.Top="208.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="595.8" Canvas.Top="145.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="835.7" Canvas.Top="216.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="390.1" Canvas.Top="135" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="131.1" Canvas.Top="182.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="181.2" Canvas.Top="17.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="746.2" Canvas.Top="229.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="162.6" Canvas.Top="105.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1044.6" Canvas.Top="203.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="12.4" Canvas.Top="175.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="727.9" Canvas.Top="17.5" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="811.3" Canvas.Top="170.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="441.3" Canvas.Top="202.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="3.5" Canvas.Top="27.2" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.7" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="24.8" Canvas.Top="146.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="667" Canvas.Top="43.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="246.5" Canvas.Top="61.2" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="826.8" Canvas.Top="12" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.7" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="130.2" Canvas.Top="114.6" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1053.8" Canvas.Top="30.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1171.4" Canvas.Top="203.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="292.9" Canvas.Top="175.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="277" Canvas.Top="202.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="414.7" Canvas.Top="204" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="855.7" Canvas.Top="169" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1162.9" Canvas.Top="45.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.7" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1083.6" Canvas.Top="145.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="587" Canvas.Top="148.4" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="568.8" Canvas.Top="177.4" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="781.9" Canvas.Top="102.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="893.4" Canvas.Top="129.2" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="352.6" Canvas.Top="172.7" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="343.3" Canvas.Top="46.6" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="88.9" Canvas.Top="151.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1073.8" Canvas.Top="189.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="899.1" Canvas.Top="220.5" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="43.7" Canvas.Top="166.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="100.1" Canvas.Top="18.5" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="226.6" Canvas.Top="139.2" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="287" Canvas.Top="46.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="795" Canvas.Top="228.6" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="72.2" Canvas.Top="91.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="179.9" Canvas.Top="185.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="247.9" Canvas.Top="117" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="321.8" Canvas.Top="39.2" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1172.7" Canvas.Top="127.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="4.9" Canvas.Top="95.1" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="276.4" Canvas.Top="95.1" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="515.5" Canvas.Top="178.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="781" Canvas.Top="221.4" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="586.4" Canvas.Top="80" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="784.8" Canvas.Top="130.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="997.3" Canvas.Top="167.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1129.5" Canvas.Top="100.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="404.5" Canvas.Top="82.3" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1127.1" Canvas.Top="162.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="942.2" Canvas.Top="47.6" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="749.5" Canvas.Top="210.6" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1029" Canvas.Top="123.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="810.2" Canvas.Top="201" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="695.1" Canvas.Top="90.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="398.8" Canvas.Top="206.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="363" Canvas.Top="201.8" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="468.8" Canvas.Top="0.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="204.1" Canvas.Top="159.4" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="206.7" Canvas.Top="217.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="958" Canvas.Top="144.1" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="390.9" Canvas.Top="172.8" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="694.1" Canvas.Top="219.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="705.1" Canvas.Top="161.6" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="265.4" Canvas.Top="10.4" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.6" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="731.6" Canvas.Top="57.7" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1068.5" Canvas.Top="187" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="934.5" Canvas.Top="158.9" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1085" Canvas.Top="185.1" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1022.2" Canvas.Top="189.3" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.4" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="1012.6" Canvas.Top="167.2" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="147.8" Canvas.Top="165.5" Width="1.2" Height="1.2" Fill="#FFFFFF" Opacity="0.5" RadiusX="1" RadiusY="1"/>
<Rectangle Canvas.Left="90.8" Canvas.Top="219.6" Width="2.2" Height="2.2" Fill="#FFFFFF" Opacity="0.3" RadiusX="1" RadiusY="1"/>
</Canvas>
    <Canvas x:Name="Brilho" IsHitTestVisible="False"><Ellipse Canvas.Left="382" Canvas.Top="-130" Width="860" Height="860" IsHitTestVisible="False"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#90FF1FA2" Offset="0"/><GradientStop Color="#55FF1FA2" Offset=".42"/><GradientStop Color="#00FF1FA2" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
</Canvas>
    <!-- o sol e o botao JOGAR -->
    <Button x:Name="BtnPlay" Cursor="Hand" FocusVisualStyle="{x:Null}" Width="1180" Height="740" HorizontalAlignment="Left" VerticalAlignment="Top">
      <Button.RenderTransform><TranslateTransform x:Name="SolMove"/></Button.RenderTransform>
      <Button.Template><ControlTemplate TargetType="Button">
        <Canvas x:Name="sol" RenderTransformOrigin="0.6881,0.4054"><Canvas.RenderTransform><ScaleTransform x:Name="cresce"/></Canvas.RenderTransform>
          <Ellipse x:Name="aura" Canvas.Left="572" Canvas.Top="60" Width="480" Height="480" Opacity="0" IsHitTestVisible="False"><Ellipse.Fill><RadialGradientBrush><GradientStop Color="#FFFF8AD2" Offset=".7"/><GradientStop Color="#66FF1FA2" Offset=".84"/><GradientStop Color="#00FF1FA2" Offset="1"/></RadialGradientBrush></Ellipse.Fill></Ellipse>
          <Ellipse Canvas.Left="634" Canvas.Top="122" Width="356" Height="356" Fill="#01FFFFFF"/>
          <Canvas Clip="M0,122H1180V338H0Z M0,342H1180V359.4H0Z M0,365.1H1180V380.9H0Z M0,388.3H1180V402.5H0Z M0,411.6H1180V424.2H0Z M0,435H1180V446H0Z M0,458.5H1180V467.9H0Z M0,482.1H1180V478H0Z"><Ellipse Canvas.Left="634" Canvas.Top="122" Width="356" Height="356"><Ellipse.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#FFFFFF" Offset="0"/><GradientStop Color="#FFD9EF" Offset="0.26"/><GradientStop Color="#FF74C6" Offset="0.56"/><GradientStop Color="#FF1FA2" Offset="0.86"/></LinearGradientBrush></Ellipse.Fill></Ellipse></Canvas>

          <StackPanel Width="300" Canvas.Left="662" Canvas.Top="208" IsHitTestVisible="False"><Path Data="M0,0 L30,18 L0,36Z" Fill="#2A0319" HorizontalAlignment="Center" Margin="6,0,0,0"/><TextBlock Text="JOGAR" FontFamily="Bahnschrift, Segoe UI" FontStretch="Condensed" FontWeight="Bold" FontSize="68" Foreground="#2A0319" HorizontalAlignment="Center" Margin="0,-2,0,0"/></StackPanel>
        </Canvas>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Trigger.EnterActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetName="aura" Storyboard.TargetProperty="Opacity" To="1" Duration="0:0:0.18" /><DoubleAnimation Storyboard.TargetName="cresce" Storyboard.TargetProperty="ScaleX" To="1.03" Duration="0:0:0.18" /><DoubleAnimation Storyboard.TargetName="cresce" Storyboard.TargetProperty="ScaleY" To="1.03" Duration="0:0:0.18" /></Storyboard></BeginStoryboard></Trigger.EnterActions>
            <Trigger.ExitActions><BeginStoryboard><Storyboard><DoubleAnimation Storyboard.TargetName="aura" Storyboard.TargetProperty="Opacity" To="0" Duration="0:0:0.3" /><DoubleAnimation Storyboard.TargetName="cresce" Storyboard.TargetProperty="ScaleX" To="1" Duration="0:0:0.3" /><DoubleAnimation Storyboard.TargetName="cresce" Storyboard.TargetProperty="ScaleY" To="1" Duration="0:0:0.3" /></Storyboard></BeginStoryboard></Trigger.ExitActions></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="aura" Property="Opacity" Value="1"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="sol" Property="Opacity" Value="0.45"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Button.Template>
    </Button>
    <Canvas IsHitTestVisible="False"><Canvas.CacheMode><BitmapCache/></Canvas.CacheMode><Path Data="M-10,452V324.2H48V452Z M18.2,324.2V302.2H19.8V324.2Z M48,452V432.7L80.7,418.7V452Z M80.7,452V399.7L111.5,385.7V452Z M111.5,452V427H118.5V417H132.4V427H139.4V452Z M139.4,452V331.1H181.3V452Z M181.3,452V378.3H231.1V452Z M231.1,452V313.8H283.3V452Z M283.3,452V412.7H296.7V402.7H323.3V412.7H336.6V452Z M336.6,452V373.5H384.6V452Z M384.6,452V419.4H395.3V409.4H416.7V419.4H427.4V452Z M432.4,452V399.8H441.9V389.8H461V399.8H470.5V452Z M470.5,452V427.5H478V417.5H493.2V427.5H500.7V452Z M500.7,452V418.6H556.3V452Z M556.3,452V361.4H596V452Z M601,452V410.7H660.7V452Z M660.7,452V414.1H687.9V452Z M687.9,452V388.5H722.3V452Z M704.3,388.5V366.5H705.9V388.5Z M722.3,452V422.7H732.7V412.7H753.6V422.7H764V452Z M764,452V422.1L819.5,408.1V452Z M819.5,452V402.8H873.4V452Z M873.4,452V412.1H922.9V452Z M922.9,452V414.5H978.3V452Z M978.3,452V395.1H1032V452Z M1032,452V416.6H1038.9V406.6H1052.6V416.6H1059.5V452Z M1064.5,452V361H1110.1V452Z M1110.1,452V362H1124V352H1151.7V362H1165.5V452Z M1165.5,452V384.8H1207.2V452Z " Fill="#5C0B42" />
<Path Data="M0,452V413.5L39.5,399.5V452Z M39.5,452V417L75.2,403V452Z M80.2,452V381.1H122.4V452Z M122.4,452V370.3H164.9V452Z M164.9,452V360.2L215.8,346.2V452Z M215.8,452V366.9H222.8V356.9H236.7V366.9H243.7V452Z M243.7,452V397.4H285.5V452Z M285.5,452V407.8H309.6V452Z M309.6,452V430.7H361.1V452Z M361.1,452V441.9L406.1,427.9V452Z M406.1,452V368.8H442.6V452Z M423.6,368.8V346.8H425.2V368.8Z M442.6,452V373.8H453V363.8H473.7V373.8H484V452Z M484,452V411H491.2V401H505.5V411H512.7V452Z M512.7,452V444.1H521.5V434.1H539.1V444.1H547.9V452Z M552.9,452V402.3H577.8V452Z M577.8,452V408.4H616V452Z M616,452V417.4H658.5V452Z M663.5,452V411.9H673.7V401.9H694.2V411.9H704.4V452Z M704.4,452V424H735.6V452Z M735.6,452V412.9H761.1V452Z M761.1,452V420.7H796V452Z M796,452V434.3H838.6V452Z M838.6,452V431.3H850.1V421.3H873.3V431.3H884.9V452Z M884.9,452V426.9L934.5,412.9V452Z M939.5,452V441.1L989.1,427.1V452Z M994.1,452V425.6H1005.6V415.6H1028.6V425.6H1040.1V452Z M1040.1,452V391.2H1048.2V381.2H1064.4V391.2H1072.5V452Z M1072.5,452V385.5H1123.6V452Z M1123.6,452V373H1133.4V363H1153.1V373H1162.9V452Z M1162.9,452V398.5H1203V452Z " Fill="#17050F" />
<Path Data="M24.5,433.5h2.6v3.4h-2.6Z M31,417.5h2.6v3.4h-2.6Z M44.5,421h2.6v3.4h-2.6Z M44.5,429h2.6v3.4h-2.6Z M44.5,437h2.6v3.4h-2.6Z M51,429h2.6v3.4h-2.6Z M57.5,429h2.6v3.4h-2.6Z M64,429h2.6v3.4h-2.6Z M85.2,431.1h2.6v3.4h-2.6Z M98.2,399.1h2.6v3.4h-2.6Z M98.2,407.1h2.6v3.4h-2.6Z M104.7,431.1h2.6v3.4h-2.6Z M111.2,431.1h2.6v3.4h-2.6Z M127.4,388.3h2.6v3.4h-2.6Z M133.9,404.3h2.6v3.4h-2.6Z M140.4,412.3h2.6v3.4h-2.6Z M140.4,444.3h2.6v3.4h-2.6Z M146.9,412.3h2.6v3.4h-2.6Z M153.4,396.3h2.6v3.4h-2.6Z M169.9,404.2h2.6v3.4h-2.6Z M169.9,420.2h2.6v3.4h-2.6Z M169.9,436.2h2.6v3.4h-2.6Z M176.4,388.2h2.6v3.4h-2.6Z M176.4,428.2h2.6v3.4h-2.6Z M182.9,380.2h2.6v3.4h-2.6Z M182.9,388.2h2.6v3.4h-2.6Z M182.9,396.2h2.6v3.4h-2.6Z M189.4,372.2h2.6v3.4h-2.6Z M189.4,380.2h2.6v3.4h-2.6Z M189.4,404.2h2.6v3.4h-2.6Z M195.9,364.2h2.6v3.4h-2.6Z M195.9,404.2h2.6v3.4h-2.6Z M195.9,420.2h2.6v3.4h-2.6Z M202.4,404.2h2.6v3.4h-2.6Z M202.4,412.2h2.6v3.4h-2.6Z M202.4,420.2h2.6v3.4h-2.6Z M208.9,372.2h2.6v3.4h-2.6Z M208.9,396.2h2.6v3.4h-2.6Z M208.9,436.2h2.6v3.4h-2.6Z M227.3,374.9h2.6v3.4h-2.6Z M227.3,382.9h2.6v3.4h-2.6Z M227.3,390.9h2.6v3.4h-2.6Z M227.3,398.9h2.6v3.4h-2.6Z M227.3,414.9h2.6v3.4h-2.6Z M233.8,422.9h2.6v3.4h-2.6Z M268.2,431.4h2.6v3.4h-2.6Z M290.5,433.8h2.6v3.4h-2.6Z M297,433.8h2.6v3.4h-2.6Z M366.1,445.9h2.6v3.4h-2.6Z M398.6,445.9h2.6v3.4h-2.6Z M411.1,386.8h2.6v3.4h-2.6Z M411.1,418.8h2.6v3.4h-2.6Z M411.1,426.8h2.6v3.4h-2.6Z M411.1,442.8h2.6v3.4h-2.6Z M417.6,402.8h2.6v3.4h-2.6Z M417.6,434.8h2.6v3.4h-2.6Z M424.1,426.8h2.6v3.4h-2.6Z M424.1,434.8h2.6v3.4h-2.6Z M430.6,402.8h2.6v3.4h-2.6Z M430.6,418.8h2.6v3.4h-2.6Z M430.6,426.8h2.6v3.4h-2.6Z M447.6,389.8h2.6v3.4h-2.6Z M447.6,421.8h2.6v3.4h-2.6Z M447.6,429.8h2.6v3.4h-2.6Z M454.1,381.8h2.6v3.4h-2.6Z M454.1,405.8h2.6v3.4h-2.6Z M460.6,381.8h2.6v3.4h-2.6Z M460.6,413.8h2.6v3.4h-2.6Z M467.1,405.8h2.6v3.4h-2.6Z M473.6,413.8h2.6v3.4h-2.6Z M473.6,429.8h2.6v3.4h-2.6Z M489,427h2.6v3.4h-2.6Z M489,435h2.6v3.4h-2.6Z M557.9,428.3h2.6v3.4h-2.6Z M557.9,436.3h2.6v3.4h-2.6Z M570.9,444.3h2.6v3.4h-2.6Z M595.8,426.4h2.6v3.4h-2.6Z M595.8,434.4h2.6v3.4h-2.6Z M602.3,442.4h2.6v3.4h-2.6Z M608.8,434.4h2.6v3.4h-2.6Z M621,435.4h2.6v3.4h-2.6Z M640.5,443.4h2.6v3.4h-2.6Z M668.5,443.9h2.6v3.4h-2.6Z M688,443.9h2.6v3.4h-2.6Z M694.5,443.9h2.6v3.4h-2.6Z M722.4,442h2.6v3.4h-2.6Z M728.9,442h2.6v3.4h-2.6Z M747.1,430.9h2.6v3.4h-2.6Z M753.6,438.9h2.6v3.4h-2.6Z M772.6,438.7h2.6v3.4h-2.6Z M779.1,438.7h2.6v3.4h-2.6Z M843.6,439.3h2.6v3.4h-2.6Z M850.1,439.3h2.6v3.4h-2.6Z M909.4,438.9h2.6v3.4h-2.6Z M964,445.1h2.6v3.4h-2.6Z M999.1,433.6h2.6v3.4h-2.6Z M1018.6,433.6h2.6v3.4h-2.6Z M1031.6,433.6h2.6v3.4h-2.6Z M1045.1,439.2h2.6v3.4h-2.6Z M1058.1,431.2h2.6v3.4h-2.6Z M1064.6,399.2h2.6v3.4h-2.6Z M1064.6,439.2h2.6v3.4h-2.6Z M1090.5,403.5h2.6v3.4h-2.6Z M1090.5,435.5h2.6v3.4h-2.6Z M1097,427.5h2.6v3.4h-2.6Z M1097,443.5h2.6v3.4h-2.6Z M1103.5,411.5h2.6v3.4h-2.6Z M1103.5,419.5h2.6v3.4h-2.6Z M1103.5,427.5h2.6v3.4h-2.6Z M1110,419.5h2.6v3.4h-2.6Z M1110,435.5h2.6v3.4h-2.6Z M1116.5,443.5h2.6v3.4h-2.6Z M1128.6,389h2.6v3.4h-2.6Z M1128.6,421h2.6v3.4h-2.6Z M1141.6,397h2.6v3.4h-2.6Z M1148.1,381h2.6v3.4h-2.6Z M1154.6,381h2.6v3.4h-2.6Z M1154.6,413h2.6v3.4h-2.6Z M1154.6,429h2.6v3.4h-2.6Z M1167.9,416.5h2.6v3.4h-2.6Z M1174.4,432.5h2.6v3.4h-2.6Z M1187.4,424.5h2.6v3.4h-2.6Z " Fill="#FFC4E8" x:Name="Lights" Opacity=".75"/>
<Rectangle Canvas.Top="452" Width="1180" Height="288"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="0,1"><GradientStop Color="#B80C75" Offset="0"/><GradientStop Color="#52083A" Offset="0.1"/><GradientStop Color="#1C0614" Offset="0.36"/><GradientStop Color="#050206" Offset="0.8"/></LinearGradientBrush></Rectangle.Fill></Rectangle>
<Rectangle Canvas.Left="0" Canvas.Top="451.3" Width="1180" Height="1.4" Fill="#FFC4E8" Opacity=".8"/>
</Canvas>
    <Canvas x:Name="RefA" IsHitTestVisible="False"><Rectangle Canvas.Left="691" Canvas.Top="465.2" Width="267.9" Height="2.3" Fill="#FF8AD2" Opacity="0.8" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="699.2" Canvas.Top="483.6" Width="206.1" Height="2.5" Fill="#FF8AD2" Opacity="0.8" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="731" Canvas.Top="502" Width="181.6" Height="2.6" Fill="#FF8AD2" Opacity="0.7" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="759" Canvas.Top="520.4" Width="129.2" Height="2.8" Fill="#FF8AD2" Opacity="0.7" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="729.6" Canvas.Top="538.8" Width="159.4" Height="3" Fill="#FF1FA2" Opacity="0.6" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="719" Canvas.Top="557.2" Width="192.2" Height="3.2" Fill="#FF1FA2" Opacity="0.6" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="717" Canvas.Top="575.6" Width="181.5" Height="3.3" Fill="#FF1FA2" Opacity="0.5" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="696.6" Canvas.Top="594" Width="212" Height="3.5" Fill="#FF1FA2" Opacity="0.4" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="766.2" Canvas.Top="612.4" Width="105" Height="3.7" Fill="#FF1FA2" Opacity="0.4" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="752.2" Canvas.Top="630.8" Width="94.3" Height="3.8" Fill="#FF1FA2" Opacity="0.3" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="755.1" Canvas.Top="649.2" Width="88.9" Height="4" Fill="#FF1FA2" Opacity="0.3" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="765.6" Canvas.Top="667.6" Width="99.2" Height="4.2" Fill="#FF1FA2" Opacity="0.2" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="737.9" Canvas.Top="686" Width="132.4" Height="4.4" Fill="#FF1FA2" Opacity="0.2" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="749.1" Canvas.Top="704.4" Width="126.6" Height="4.5" Fill="#FF1FA2" Opacity="0.1" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="736.8" Canvas.Top="722.8" Width="147.3" Height="4.7" Fill="#FF1FA2" Opacity="0.1" RadiusX="2" RadiusY="2"/></Canvas>
    <Canvas x:Name="RefB" IsHitTestVisible="False"><Canvas.RenderTransform><TranslateTransform x:Name="RefMove"/></Canvas.RenderTransform><Rectangle Canvas.Left="708.4" Canvas.Top="456" Width="236.6" Height="2.2" Fill="#FF8AD2" Opacity="0.8" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="704.9" Canvas.Top="474.4" Width="197.4" Height="2.4" Fill="#FF8AD2" Opacity="0.8" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="696.7" Canvas.Top="492.8" Width="240.4" Height="2.5" Fill="#FF8AD2" Opacity="0.7" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="725.3" Canvas.Top="511.2" Width="206" Height="2.7" Fill="#FF8AD2" Opacity="0.7" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="709.8" Canvas.Top="529.6" Width="211.9" Height="2.9" Fill="#FF8AD2" Opacity="0.6" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="716.8" Canvas.Top="548" Width="223.6" Height="3.1" Fill="#FF1FA2" Opacity="0.6" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="695.2" Canvas.Top="566.4" Width="212.9" Height="3.2" Fill="#FF1FA2" Opacity="0.5" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="709.4" Canvas.Top="584.8" Width="217.9" Height="3.4" Fill="#FF1FA2" Opacity="0.5" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="727.7" Canvas.Top="603.2" Width="190.5" Height="3.6" Fill="#FF1FA2" Opacity="0.4" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="721.9" Canvas.Top="621.6" Width="191.6" Height="3.8" Fill="#FF1FA2" Opacity="0.4" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="739.5" Canvas.Top="640" Width="151.4" Height="3.9" Fill="#FF1FA2" Opacity="0.3" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="724.9" Canvas.Top="658.4" Width="176.2" Height="4.1" Fill="#FF1FA2" Opacity="0.3" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="723.6" Canvas.Top="676.8" Width="143.9" Height="4.3" Fill="#FF1FA2" Opacity="0.2" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="754.2" Canvas.Top="695.2" Width="106.7" Height="4.5" Fill="#FF1FA2" Opacity="0.2" RadiusX="2" RadiusY="2"/>
<Rectangle Canvas.Left="729.4" Canvas.Top="713.6" Width="143.6" Height="4.6" Fill="#FF1FA2" Opacity="0.1" RadiusX="2" RadiusY="2"/></Canvas>
    <Canvas IsHitTestVisible="False"><Canvas.CacheMode><BitmapCache/></Canvas.CacheMode><Rectangle Canvas.Left="1088.3" Canvas.Top="592" Width="52.3" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="1137.5" Canvas.Top="496.8" Width="20" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="243.3" Canvas.Top="562" Width="48.3" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="111.5" Canvas.Top="648.5" Width="67.5" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="934.7" Canvas.Top="672.8" Width="55.6" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="166.4" Canvas.Top="695.2" Width="43.7" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="327.4" Canvas.Top="649.8" Width="35.3" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="319.1" Canvas.Top="596.9" Width="52.9" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="347.9" Canvas.Top="618.5" Width="68.1" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="972.2" Canvas.Top="514.5" Width="71.2" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="258.2" Canvas.Top="506.5" Width="21.7" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="1090.4" Canvas.Top="644.9" Width="15.5" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="66.1" Canvas.Top="591.8" Width="16.4" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="2.3" Canvas.Top="617.3" Width="37.7" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="525.6" Canvas.Top="539.8" Width="56.4" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="1139.9" Canvas.Top="459.5" Width="61.6" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="463.7" Canvas.Top="707.8" Width="25.9" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="865.5" Canvas.Top="470.8" Width="74" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="529.2" Canvas.Top="509.7" Width="48.6" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="943.7" Canvas.Top="513.4" Width="59.7" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="703.6" Canvas.Top="465.9" Width="28" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="695.2" Canvas.Top="708.4" Width="67" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="786.5" Canvas.Top="660.2" Width="57.4" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="886.1" Canvas.Top="550" Width="43.1" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="382.9" Canvas.Top="494.1" Width="15.1" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="967" Canvas.Top="629" Width="19.7" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="355.8" Canvas.Top="581.9" Width="42.4" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="327.6" Canvas.Top="672.6" Width="34.7" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="235.7" Canvas.Top="503.7" Width="30.5" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="132.9" Canvas.Top="722.3" Width="51.1" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="715.4" Canvas.Top="629.2" Width="18.9" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="326.7" Canvas.Top="667.4" Width="61.8" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="853.2" Canvas.Top="485.8" Width="63.3" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="909.7" Canvas.Top="546.4" Width="70.7" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="1051" Canvas.Top="698.6" Width="33.5" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="502.5" Canvas.Top="489.3" Width="18.6" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="997.2" Canvas.Top="722.7" Width="66.2" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="767.5" Canvas.Top="547.6" Width="49.6" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="136.2" Canvas.Top="512.9" Width="72.5" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="219.1" Canvas.Top="676.9" Width="71.9" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="762" Canvas.Top="587.4" Width="30" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="18.6" Canvas.Top="517.9" Width="17.8" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="371" Canvas.Top="645.2" Width="56" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="924.6" Canvas.Top="471.8" Width="25.9" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="526.9" Canvas.Top="678.4" Width="23.6" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="291.5" Canvas.Top="521.2" Width="37.2" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="734.4" Canvas.Top="652.7" Width="29.8" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="773.5" Canvas.Top="524.4" Width="19.6" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="665.9" Canvas.Top="467.3" Width="49.6" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="504.3" Canvas.Top="627.2" Width="25.5" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="901" Canvas.Top="500.6" Width="45.7" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="847.8" Canvas.Top="659.7" Width="24" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="241.3" Canvas.Top="512.9" Width="37.6" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="483" Canvas.Top="514.2" Width="56.1" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="994" Canvas.Top="480" Width="32.1" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="244.5" Canvas.Top="546.1" Width="49.4" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Rectangle Canvas.Left="907.7" Canvas.Top="673.2" Width="16" Height="1.2" Fill="#FF74C6" Opacity="0.1"/>
<Rectangle Canvas.Left="275.1" Canvas.Top="507.1" Width="68.3" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="1034.7" Canvas.Top="495.1" Width="71.6" Height="1.2" Fill="#FF74C6" Opacity="0.3"/>
<Rectangle Canvas.Left="807.2" Canvas.Top="685.1" Width="54.7" Height="1.2" Fill="#FF74C6" Opacity="0.2"/>
<Path Data="M1101.5,760 Q1106.9,452 1076,200 L1081,200 Q1120.4,480 1122.5,760Z" Fill="#060205" />
<Path Data="F1 M1078,198 Q996.3,170.3 929.5,250.1 Q996.3,176.3 1078,203Z M1061.8,195.7 L1049.5,224.9 L1053.8,194.3Z M1054.6,194.4 L1040.7,227.5 L1046.7,193.5Z M1047.5,193.6 L1032.1,230.1 L1039.6,193.1Z M1040.4,193.1 L1023.9,232.6 L1032.6,193.2Z M1033.4,193.1 L1015.9,234.9 L1025.7,193.6Z M1026.5,193.6 L1008.2,237 L1018.8,194.5Z M1019.6,194.4 L1000.9,238.9 L1012,195.8Z M1012.7,195.6 L993.9,240.6 L1005.2,197.5Z M1006,197.3 L987.2,242.1 L998.5,199.7Z M999.3,199.4 L980.8,243.3 L991.9,202.2Z M992.6,201.9 L974.8,244.4 L985.3,205.2Z M986,204.8 L969.1,245.2 L978.8,208.6Z M979.5,208.2 L963.7,245.9 L972.3,212.4Z M973,211.9 L958.6,246.4 L965.9,216.6Z M966.6,216.1 L953.7,246.9 L959.6,221.3Z M960.3,220.7 L949.1,247.3 L953.3,226.3Z M954,225.8 L944.7,247.8 L947.1,231.8Z M947.8,231.2 L940.6,248.4 L940.9,237.7Z M941.6,237.1 L936.5,249.2 L934.8,244.1Z M935.5,243.4 L932.7,250.1 L929.5,250.1Z M1078,198 Q1003,120.6 941.6,217.3 Q1003,126.6 1078,203Z M1063.1,186.4 L1050.9,215.6 L1055.8,180.9Z M1056.5,181.4 L1042.6,214.5 L1049.3,176.7Z M1050,177.1 L1034.6,213.6 L1042.8,173.1Z M1043.5,173.5 L1026.9,212.9 L1036.3,170.3Z M1037.1,170.6 L1019.5,212.3 L1030,168.1Z M1030.7,168.3 L1012.4,211.8 L1023.7,166.6Z M1024.4,166.8 L1005.6,211.3 L1017.4,165.8Z M1018.1,165.9 L999.2,210.9 L1011.2,165.7Z M1011.9,165.7 L993.1,210.5 L1005,166.3Z M1005.7,166.2 L987.3,210.2 L998.9,167.6Z M999.6,167.4 L981.8,209.9 L992.9,169.6Z M993.6,169.3 L976.6,209.7 L986.9,172.2Z M987.6,171.9 L971.7,209.6 L981,175.6Z M981.6,175.2 L967.1,209.6 L975.1,179.6Z M975.7,179.1 L962.8,209.9 L969.3,184.3Z M969.9,183.8 L958.7,210.4 L963.5,189.7Z M964.1,189.1 L954.9,211.1 L957.8,195.8Z M958.4,195.1 L951.2,212.3 L952.1,202.6Z M952.8,201.8 L947.7,213.9 L946.5,210.1Z M947.2,209.2 L944.3,216 L941.6,217.3Z M1078,198 Q1034.2,88 998.3,186.6 Q1034.2,94 1078,203Z M1069.3,180.3 L1057,209.5 L1065,171.9Z M1065.5,172.7 L1051.5,205.8 L1061.2,165.3Z M1061.6,166 L1046.3,202.5 L1057.4,159.5Z M1057.8,160.1 L1041.3,199.5 L1053.7,154.5Z M1054.1,155 L1036.6,196.7 L1049.9,150.4Z M1050.4,150.8 L1032.1,194.2 L1046.3,147Z M1046.7,147.4 L1028,191.9 L1042.6,144.5Z M1043,144.8 L1024.1,189.8 L1039,142.9Z M1039.4,143 L1020.6,187.8 L1035.4,142.1Z M1035.8,142.1 L1017.3,186 L1031.8,142Z M1032.2,142 L1014.4,184.5 L1028.3,142.9Z M1028.7,142.7 L1011.7,183.1 L1024.8,144.5Z M1025.2,144.3 L1009.3,182 L1021.3,147Z M1021.7,146.7 L1007.2,181.2 L1017.9,150.3Z M1018.3,149.9 L1005.3,180.7 L1014.5,154.5Z M1014.9,154 L1003.7,180.5 L1011.1,159.4Z M1011.5,158.8 L1002.2,180.9 L1007.8,165.2Z M1008.1,164.5 L1000.9,181.7 L1004.5,171.8Z M1004.8,171.1 L999.8,183.1 L1001.2,179.3Z M1001.6,178.4 L998.7,185.2 L998.3,186.6Z M1078,198 Q1070.9,85.6 1065.1,175.8 Q1070.9,91.6 1078,203Z M1076.6,179.7 L1064.3,208.9 L1075.9,171.1Z M1076,171.9 L1062.1,205 L1075.3,164.1Z M1075.4,164.9 L1060,201.4 L1074.7,158Z M1074.7,158.6 L1058.2,198 L1074.1,152.7Z M1074.1,153.2 L1056.6,194.9 L1073.5,148.1Z M1073.5,148.6 L1055.3,192 L1072.9,144.4Z M1072.9,144.8 L1054.2,189.3 L1072.3,141.5Z M1072.4,141.8 L1053.5,186.8 L1071.7,139.4Z M1071.8,139.6 L1053,184.3 L1071.1,138.1Z M1071.2,138.2 L1052.7,182.1 L1070.5,137.5Z M1070.6,137.6 L1052.8,180 L1070,137.8Z M1070,137.8 L1053.1,178.1 L1069.4,138.9Z M1069.5,138.8 L1053.6,176.5 L1068.9,140.8Z M1068.9,140.6 L1054.4,175.1 L1068.3,143.6Z M1068.4,143.2 L1055.4,174 L1067.8,147.1Z M1067.8,146.6 L1056.6,173.2 L1067.2,151.4Z M1067.3,150.9 L1058,172.9 L1066.7,156.5Z M1066.7,155.9 L1059.5,173.1 L1066.1,162.4Z M1066.2,161.7 L1061.1,173.8 L1065.6,169.2Z M1065.7,168.4 L1062.8,175.2 L1065.1,175.8Z M1078,198 Q1108.2,84.1 1132.9,180.2 Q1108.2,90.1 1078,203Z M1084,179.5 L1096.3,208.7 L1086.9,170.8Z M1086.6,171.6 L1100.6,204.7 L1089.6,163.8Z M1089.3,164.5 L1104.6,201.1 L1092.2,157.7Z M1091.9,158.3 L1108.4,197.7 L1094.8,152.4Z M1094.5,152.9 L1112,194.7 L1097.3,147.9Z M1097.1,148.4 L1115.3,191.8 L1099.9,144.3Z M1099.6,144.6 L1118.3,189.2 L1102.4,141.5Z M1102.1,141.8 L1121,186.8 L1104.9,139.5Z M1104.6,139.7 L1123.4,184.5 L1107.4,138.4Z M1107.1,138.5 L1125.6,182.4 L1109.8,138.1Z M1109.6,138.1 L1127.4,180.6 L1112.3,138.7Z M1112,138.6 L1128.9,178.9 L1114.7,140.1Z M1114.4,139.9 L1130.2,177.6 L1117.1,142.3Z M1116.8,142 L1131.3,176.5 L1119.4,145.3Z M1119.2,145 L1132.1,175.7 L1121.8,149.2Z M1121.5,148.7 L1132.7,175.3 L1124.1,153.9Z M1123.8,153.4 L1133.1,175.4 L1126.4,159.5Z M1126.1,158.8 L1133.4,176 L1128.7,165.9Z M1128.4,165.1 L1133.5,177.2 L1130.9,173.1Z M1130.7,172.3 L1133.5,179.1 L1132.9,180.2Z M1078,198 Q1146.3,105.1 1202.1,206 Q1146.3,111.1 1078,203Z M1091.5,183.5 L1103.8,212.7 L1098.2,176.7Z M1097.5,177.3 L1111.4,210.5 L1104.2,171.4Z M1103.5,171.9 L1118.8,208.5 L1110.1,166.8Z M1109.4,167.3 L1126,206.7 L1115.9,163Z M1115.3,163.4 L1132.8,205.2 L1121.7,160Z M1121.1,160.3 L1139.3,203.8 L1127.5,157.8Z M1126.8,158 L1145.5,202.5 L1133.2,156.3Z M1132.5,156.4 L1151.4,201.4 L1138.8,155.6Z M1138.2,155.6 L1157,200.4 L1144.4,155.7Z M1143.8,155.6 L1162.2,199.5 L1149.9,156.5Z M1149.3,156.3 L1167.2,198.8 L1155.4,158.1Z M1154.8,157.9 L1171.8,198.2 L1160.9,160.4Z M1160.3,160.1 L1176.1,197.8 L1166.3,163.6Z M1165.7,163.2 L1180.2,197.7 L1171.6,167.5Z M1171,167 L1184,197.8 L1176.9,172.1Z M1176.4,171.6 L1187.5,198.2 L1182.2,177.6Z M1181.6,176.9 L1190.9,199 L1187.4,183.8Z M1186.8,183.1 L1194,200.2 L1192.5,190.8Z M1192,189.9 L1197,202 L1197.6,198.5Z M1197.1,197.6 L1199.9,204.4 L1202.1,206Z M1078,198 Q1158.7,161.5 1224.7,243.7 Q1158.7,167.5 1078,203Z M1094,194 L1106.3,223.3 L1101.9,191.9Z M1101.1,192.1 L1115,225.2 L1108.9,190.5Z M1108.1,190.6 L1123.5,227.2 L1115.9,189.6Z M1115.1,189.6 L1131.7,229.1 L1122.8,189.1Z M1122,189.1 L1139.6,230.8 L1129.7,189.1Z M1128.9,189 L1147.2,232.5 L1136.5,189.5Z M1135.7,189.4 L1154.4,234 L1143.2,190.4Z M1142.5,190.3 L1161.3,235.3 L1149.9,191.8Z M1149.1,191.6 L1167.9,236.4 L1156.5,193.6Z M1155.8,193.4 L1174.2,237.3 L1163.1,195.9Z M1162.3,195.6 L1180.2,238.1 L1169.6,198.7Z M1168.8,198.3 L1185.8,238.7 L1176,201.9Z M1175.3,201.5 L1191.1,239.2 L1182.4,205.6Z M1181.7,205.2 L1196.1,239.6 L1188.7,209.8Z M1188,209.3 L1200.9,240 L1195,214.4Z M1194.3,213.8 L1205.4,240.4 L1201.2,219.5Z M1200.5,218.9 L1209.7,240.9 L1207.3,225Z M1206.6,224.4 L1213.8,241.6 L1213.4,231Z M1212.7,230.3 L1217.8,242.4 L1219.4,237.5Z M1218.8,236.8 L1221.6,243.6 L1224.7,243.7Z M1078,198 Q1143.6,214.9 1197.3,270.1 Q1143.6,220.9 1078,203Z M1091,203.9 L1103.3,233.2 L1097.4,206.1Z M1096.8,205.9 L1110.7,239 L1103.1,208.3Z M1102.5,208 L1117.9,244.6 L1108.8,210.6Z M1108.2,210.3 L1124.7,249.7 L1114.4,213Z M1113.8,212.7 L1131.4,254.5 L1120,215.6Z M1119.4,215.3 L1137.7,258.7 L1125.6,218.3Z M1124.9,217.9 L1143.6,262.5 L1131,221.1Z M1130.4,220.8 L1149.3,265.8 L1136.5,224.1Z M1135.9,223.7 L1154.7,268.5 L1141.8,227.2Z M1141.3,226.8 L1159.7,270.8 L1147.2,230.4Z M1146.6,230.1 L1164.4,272.5 L1152.5,233.8Z M1151.9,233.5 L1168.8,273.8 L1157.7,237.4Z M1157.1,237 L1173,274.7 L1162.9,241Z M1162.3,240.6 L1176.8,275.1 L1168,244.9Z M1167.5,244.4 L1180.4,275.2 L1173.1,248.8Z M1172.6,248.4 L1183.7,274.9 L1178.2,252.9Z M1177.6,252.4 L1186.9,274.5 L1183.2,257.1Z M1182.6,256.6 L1189.8,273.8 L1188.1,261.5Z M1187.6,261 L1192.7,273.1 L1193,266Z M1192.5,265.5 L1195.3,272.3 L1197.3,270.1Z M1078,198 Q1013,160.8 959.8,230.6 Q1013,166.8 1078,203Z M1065.1,193.8 L1052.8,223 L1058.8,191.5Z M1059.4,191.7 L1045.5,224.8 L1053.1,189.8Z M1053.7,190 L1038.4,226.5 L1047.5,188.6Z M1048.1,188.7 L1031.5,228.1 L1041.9,187.7Z M1042.5,187.8 L1025,229.5 L1036.4,187.3Z M1037,187.4 L1018.7,230.8 L1030.9,187.3Z M1031.5,187.3 L1012.8,231.9 L1025.5,187.8Z M1026.1,187.7 L1007.2,232.7 L1020.1,188.6Z M1020.7,188.5 L1001.9,233.3 L1014.7,189.9Z M1015.3,189.7 L996.9,233.7 L1009.5,191.6Z M1010,191.4 L992.2,233.8 L1004.2,193.7Z M1004.8,193.4 L987.8,233.8 L999,196.2Z M999.6,195.9 L983.8,233.6 L993.9,199.1Z M994.5,198.8 L980,233.2 L988.8,202.5Z M989.4,202.1 L976.4,232.8 L983.7,206.2Z M984.3,205.8 L973.1,232.4 L978.7,210.4Z M979.3,209.9 L970,232 L973.8,215Z M974.3,214.5 L967.1,231.7 L968.9,220Z M969.4,219.4 L964.4,231.5 L964,225.5Z M964.6,224.8 L961.7,231.6 L959.8,230.6Z " Fill="#060205" />
<Path Data="M1163.6,760 Q1174.1,529 1184,340 L1189,340 Q1184.9,550 1180.4,760Z" Fill="#060205" />
<Path Data="F1 M1186,338 Q1120.6,315.6 1067.2,380 Q1120.6,321.6 1186,343Z M1173,336.5 L1163.2,359.9 L1166.7,335.4Z M1167.3,335.5 L1156.2,362 L1161,334.8Z M1161.6,334.9 L1149.3,364.1 L1155.3,334.5Z M1155.9,334.5 L1142.7,366.1 L1149.7,334.5Z M1150.3,334.5 L1136.3,367.9 L1144.2,334.9Z M1144.8,334.8 L1130.2,369.6 L1138.7,335.6Z M1139.3,335.5 L1124.3,371.1 L1133.2,336.6Z M1133.8,336.5 L1118.7,372.5 L1127.8,338Z M1128.4,337.8 L1113.3,373.7 L1122.4,339.7Z M1123,339.5 L1108.3,374.7 L1117.1,341.8Z M1117.7,341.5 L1103.4,375.5 L1111.8,344.1Z M1112.4,343.9 L1098.9,376.2 L1106.6,346.9Z M1107.2,346.5 L1094.5,376.7 L1101.5,349.9Z M1102,349.6 L1090.5,377.1 L1096.3,353.3Z M1096.9,352.9 L1086.6,377.5 L1091.3,357Z M1091.8,356.6 L1082.9,377.9 L1086.2,361.1Z M1086.8,360.6 L1079.4,378.3 L1081.3,365.5Z M1081.8,365 L1076,378.7 L1076.3,370.2Z M1076.9,369.7 L1072.8,379.3 L1071.5,375.3Z M1072,374.7 L1069.7,380.1 L1067.2,380Z M1186,338 Q1126,275.9 1076.9,353.9 Q1126,281.9 1186,343Z M1174.1,329.1 L1164.3,352.5 L1168.2,324.7Z M1168.8,325.1 L1157.7,351.6 L1163,321.3Z M1163.6,321.7 L1151.3,350.9 L1157.8,318.5Z M1158.4,318.8 L1145.2,350.3 L1152.7,316.2Z M1153.2,316.4 L1139.2,349.8 L1147.6,314.5Z M1148.1,314.7 L1133.5,349.4 L1142.5,313.3Z M1143.1,313.4 L1128.1,349 L1137.5,312.7Z M1138.1,312.7 L1123,348.7 L1132.5,312.6Z M1133.1,312.6 L1118,348.4 L1127.6,313.1Z M1128.2,313 L1113.4,348.1 L1122.7,314.1Z M1123.3,313.9 L1109,347.9 L1117.9,315.7Z M1118.4,315.5 L1104.9,347.7 L1113.1,317.8Z M1113.6,317.5 L1101,347.7 L1108.4,320.5Z M1108.9,320.1 L1097.3,347.7 L1103.7,323.7Z M1104.2,323.3 L1093.9,347.9 L1099,327.5Z M1099.5,327 L1090.6,348.3 L1094.4,331.8Z M1094.9,331.3 L1087.5,348.9 L1089.8,336.7Z M1090.3,336.1 L1084.6,349.8 L1085.3,342.1Z M1085.8,341.5 L1081.7,351.1 L1080.8,348.1Z M1081.3,347.4 L1079,352.8 L1076.9,353.9Z M1186,338 Q1150.9,249.8 1122.3,329.3 Q1150.9,255.8 1186,343Z M1179.1,324.2 L1169.2,347.6 L1175.6,317.5Z M1176,318.2 L1164.8,344.7 L1172.6,312.2Z M1172.9,312.8 L1160.6,342 L1169.5,307.6Z M1169.9,308.1 L1156.6,339.6 L1166.5,303.6Z M1166.9,304 L1152.8,337.4 L1163.6,300.3Z M1163.9,300.6 L1149.3,335.4 L1160.6,297.6Z M1160.9,297.9 L1146,333.5 L1157.7,295.6Z M1158,295.8 L1142.9,331.8 L1154.8,294.3Z M1155.1,294.4 L1140,330.3 L1151.9,293.6Z M1152.2,293.7 L1137.5,328.8 L1149,293.6Z M1149.4,293.6 L1135.1,327.6 L1146.2,294.3Z M1146.5,294.2 L1133,326.5 L1143.4,295.6Z M1143.7,295.4 L1131.1,325.6 L1140.7,297.6Z M1141,297.4 L1129.4,324.9 L1137.9,300.3Z M1138.2,299.9 L1127.9,324.5 L1135.2,303.6Z M1135.5,303.2 L1126.5,324.4 L1132.5,307.5Z M1132.8,307.1 L1125.4,324.7 L1129.8,312.2Z M1130.1,311.6 L1124.3,325.4 L1127.2,317.5Z M1127.5,316.8 L1123.4,326.5 L1124.6,323.4Z M1124.8,322.7 L1122.6,328.2 L1122.3,329.3Z M1186,338 Q1180.3,247.9 1175.7,320.7 Q1180.3,253.9 1186,343Z M1184.9,323.8 L1175.1,347.2 L1184.3,316.8Z M1184.4,317.5 L1173.3,344 L1183.8,311.3Z M1183.9,311.9 L1171.6,341.1 L1183.3,306.4Z M1183.4,306.9 L1170.2,338.4 L1182.9,302.1Z M1182.9,302.6 L1168.9,336 L1182.4,298.5Z M1182.4,298.9 L1167.8,333.6 L1181.9,295.5Z M1182,295.8 L1167,331.5 L1181.4,293.2Z M1181.5,293.4 L1166.4,329.4 L1181,291.5Z M1181,291.6 L1166,327.5 L1180.5,290.4Z M1180.5,290.5 L1165.8,325.7 L1180,290Z M1180.1,290.1 L1165.8,324 L1179.6,290.3Z M1179.6,290.2 L1166.1,322.5 L1179.1,291.2Z M1179.2,291 L1166.5,321.2 L1178.7,292.7Z M1178.7,292.5 L1167.2,320.1 L1178.2,294.8Z M1178.3,294.6 L1168,319.2 L1177.8,297.7Z M1177.8,297.3 L1168.9,318.6 L1177.4,301.1Z M1177.4,300.7 L1170,318.3 L1176.9,305.2Z M1177,304.7 L1171.2,318.5 L1176.5,309.9Z M1176.6,309.4 L1172.5,319.1 L1176.1,315.3Z M1176.1,314.7 L1173.8,320.1 L1175.7,320.7Z M1186,338 Q1210.2,246.7 1229.9,324.2 Q1210.2,252.7 1186,343Z M1190.8,323.6 L1200.6,347 L1193.1,316.6Z M1192.9,317.3 L1204,343.8 L1195.3,311Z M1195,311.6 L1207.3,340.8 L1197.3,306.1Z M1197.1,306.6 L1210.4,338.2 L1199.4,301.9Z M1199.2,302.3 L1213.2,335.7 L1201.5,298.3Z M1201.2,298.7 L1215.8,333.5 L1203.5,295.4Z M1203.3,295.7 L1218.2,331.4 L1205.5,293.2Z M1205.3,293.4 L1220.4,329.4 L1207.5,291.6Z M1207.3,291.8 L1222.3,327.6 L1209.5,290.7Z M1209.3,290.8 L1224,326 L1211.5,290.5Z M1211.2,290.5 L1225.5,324.5 L1213.4,290.9Z M1213.2,290.9 L1226.8,323.2 L1215.3,292Z M1215.1,291.9 L1227.8,322 L1217.2,293.8Z M1217,293.6 L1228.6,321.2 L1219.1,296.3Z M1218.9,296 L1229.3,320.6 L1221,299.4Z M1220.8,299 L1229.7,320.3 L1222.9,303.2Z M1222.7,302.7 L1230.1,320.3 L1224.7,307.6Z M1224.5,307.1 L1230.3,320.8 L1226.5,312.7Z M1226.3,312.1 L1230.4,321.8 L1228.3,318.5Z M1228.1,317.8 L1230.4,323.3 L1229.9,324.2Z M1186,338 Q1240.6,263.5 1285.3,344.8 Q1240.6,269.5 1186,343Z M1196.8,326.8 L1206.6,350.2 L1202.2,321.4Z M1201.6,321.9 L1212.8,348.4 L1206.9,317.1Z M1206.4,317.6 L1218.7,346.8 L1211.6,313.5Z M1211.1,313.8 L1224.4,345.4 L1216.3,310.4Z M1215.8,310.7 L1229.8,344.1 L1221,308Z M1220.4,308.3 L1235,343 L1225.6,306.2Z M1225.1,306.4 L1240,342 L1230.1,305Z M1229.6,305.1 L1244.7,341.1 L1234.6,304.5Z M1234.1,304.5 L1249.2,340.3 L1239.1,304.5Z M1238.6,304.5 L1253.4,339.6 L1243.6,305.2Z M1243.1,305.1 L1257.3,339 L1248,306.5Z M1247.5,306.3 L1261,338.6 L1252.3,308.3Z M1251.8,308.1 L1264.5,338.3 L1256.6,310.9Z M1256.2,310.5 L1267.7,338.1 L1260.9,314Z M1260.4,313.6 L1270.8,338.2 L1265.1,317.7Z M1264.7,317.3 L1273.6,338.5 L1269.3,322.1Z M1268.9,321.5 L1276.3,339.2 L1273.5,327Z M1273,326.4 L1278.8,340.2 L1277.6,332.6Z M1277.2,332 L1281.2,341.6 L1281.7,338.8Z M1281.2,338.1 L1283.5,343.5 L1285.3,344.8Z M1186,338 Q1250.6,308.6 1303.4,374.9 Q1250.6,314.6 1186,343Z M1198.8,335.2 L1208.6,358.6 L1205.1,333.5Z M1204.5,333.7 L1215.6,360.2 L1210.7,332.4Z M1210.1,332.5 L1222.4,361.7 L1216.3,331.6Z M1215.7,331.7 L1228.9,363.2 L1221.8,331.3Z M1221.2,331.3 L1235.3,364.7 L1227.3,331.2Z M1226.7,331.2 L1241.3,366 L1232.8,331.6Z M1232.2,331.5 L1247.1,367.2 L1238.2,332.3Z M1237.6,332.2 L1252.7,368.2 L1243.5,333.4Z M1242.9,333.3 L1258,369.1 L1248.8,334.9Z M1248.2,334.7 L1263,369.9 L1254,336.7Z M1253.5,336.5 L1267.7,370.5 L1259.2,338.9Z M1258.7,338.7 L1272.2,371 L1264.4,341.5Z M1263.8,341.2 L1276.5,371.4 L1269.5,344.5Z M1268.9,344.1 L1280.5,371.7 L1274.6,347.8Z M1274,347.4 L1284.3,372 L1279.6,351.5Z M1279,351.1 L1287.9,372.3 L1284.5,355.6Z M1284,355.1 L1291.4,372.7 L1289.4,360Z M1288.9,359.5 L1294.7,373.3 L1294.3,364.8Z M1293.8,364.3 L1297.8,373.9 L1299.1,370Z M1298.6,369.4 L1300.9,374.9 L1303.4,374.9Z M1186,338 Q1238.5,351.3 1281.5,396.1 Q1238.5,357.3 1186,343Z M1196.4,343.1 L1206.2,366.5 L1201.5,344.9Z M1201,344.7 L1212.2,371.2 L1206.1,346.6Z M1205.6,346.4 L1217.9,375.7 L1210.7,348.5Z M1210.2,348.2 L1223.4,379.8 L1215.2,350.4Z M1214.7,350.2 L1228.7,383.6 L1219.6,352.4Z M1219.1,352.2 L1233.7,387 L1224,354.6Z M1223.6,354.4 L1238.5,390 L1228.4,356.9Z M1227.9,356.6 L1243.1,392.6 L1232.8,359.3Z M1232.3,359 L1247.3,394.8 L1237.1,361.8Z M1236.6,361.5 L1251.4,396.6 L1241.3,364.4Z M1240.9,364.1 L1255.1,398 L1245.6,367.1Z M1245.1,366.8 L1258.7,399.1 L1249.8,369.9Z M1249.3,369.6 L1262,399.7 L1253.9,372.8Z M1253.5,372.5 L1265,400.1 L1258,375.9Z M1257.6,375.5 L1267.9,400.1 L1262.1,379Z M1261.7,378.7 L1270.6,400 L1266.1,382.3Z M1265.7,381.9 L1273.1,399.6 L1270.1,385.7Z M1269.7,385.3 L1275.5,399.1 L1274.1,389.2Z M1273.7,388.8 L1277.7,398.5 L1278,392.8Z M1277.6,392.4 L1279.9,397.8 L1281.5,396.1Z M1186,338 Q1134,308 1091.4,364.5 Q1134,314 1186,343Z M1175.7,335 L1165.9,358.4 L1170.6,333.2Z M1171.1,333.3 L1160,359.8 L1166.1,331.8Z M1166.6,332 L1154.3,361.2 L1161.6,330.8Z M1162.1,330.9 L1148.8,362.5 L1157.1,330.2Z M1157.6,330.2 L1143.6,363.6 L1152.7,329.9Z M1153.2,329.9 L1138.6,364.6 L1148.3,329.9Z M1148.8,329.9 L1133.8,365.5 L1144,330.2Z M1144.4,330.2 L1129.3,366.2 L1139.7,330.9Z M1140.1,330.8 L1125.1,366.6 L1135.4,331.9Z M1135.9,331.8 L1121.1,366.9 L1131.2,333.2Z M1131.6,333.1 L1117.4,367 L1127,334.9Z M1127.4,334.7 L1113.9,367 L1122.8,336.9Z M1123.3,336.7 L1110.6,366.8 L1118.7,339.3Z M1119.2,339 L1107.6,366.6 L1114.6,342Z M1115.1,341.6 L1104.8,366.2 L1110.6,345Z M1111,344.6 L1102.1,365.9 L1106.6,348.3Z M1107,347.9 L1099.6,365.6 L1102.6,352Z M1103.1,351.6 L1097.3,365.3 L1098.7,356Z M1099.2,355.6 L1095.1,365.2 L1094.8,360.4Z M1095.3,359.9 L1093,365.3 L1091.4,364.5Z " Fill="#060205" />
<Path Data="M563.48,455 Q567.5,397.8 574,351 L579,351 Q570.7,403 568.52,455Z" Fill="#12030C" />
<Path Data="F1 M576,349 Q556.4,341.6 540.4,363 Q556.4,347.6 576,354Z M572.1,350 L569.2,357 L570.2,349.6Z M570.4,349.7 L567.1,357.6 L568.5,349.4Z M568.7,349.5 L565,358.2 L566.8,349.4Z M567,349.4 L563,358.8 L565.1,349.4Z M565.3,349.4 L561.1,359.4 L563.4,349.5Z M563.6,349.5 L559.3,359.9 L561.8,349.7Z M562,349.7 L557.5,360.3 L560.2,350Z M560.3,350 L555.8,360.7 L558.5,350.4Z M558.7,350.4 L554.2,361.1 L556.9,350.9Z M557.1,350.9 L552.7,361.4 L555.3,351.5Z M555.5,351.5 L551.2,361.6 L553.8,352.2Z M553.9,352.2 L549.9,361.8 L552.2,353.1Z M552.4,353 L548.6,362 L550.6,354Z M550.8,353.9 L547.3,362.1 L549.1,355Z M549.3,354.9 L546.2,362.3 L547.6,356.1Z M547.7,356 L545.1,362.4 L546.1,357.3Z M546.2,357.2 L544,362.5 L544.6,358.6Z M544.7,358.5 L543,362.6 L543.1,360.1Z M543.3,359.9 L542,362.8 L541.6,361.6Z M541.8,361.4 L541.1,363 L540.4,363Z M576,349 Q558,329.7 543.3,355.2 Q558,335.7 576,354Z M572.4,347.7 L569.5,354.8 L570.7,346.4Z M570.8,346.5 L567.5,354.5 L569.1,345.4Z M569.3,345.5 L565.6,354.3 L567.5,344.6Z M567.7,344.6 L563.7,354.1 L566,343.9Z M566.2,343.9 L562,354 L564.5,343.3Z M564.6,343.4 L560.3,353.8 L563,343Z M563.1,343 L558.6,353.7 L561.5,342.8Z M561.6,342.8 L557.1,353.6 L560,342.8Z M560.1,342.8 L555.6,353.5 L558.5,342.9Z M558.7,342.9 L554.2,353.4 L557,343.2Z M557.2,343.2 L552.9,353.4 L555.6,343.7Z M555.7,343.6 L551.7,353.3 L554.1,344.3Z M554.3,344.3 L550.5,353.3 L552.7,345.1Z M552.9,345 L549.4,353.3 L551.3,346.1Z M551.5,346 L548.4,353.4 L549.9,347.2Z M550.1,347.1 L547.4,353.5 L548.5,348.5Z M548.7,348.4 L546.5,353.7 L547.1,350Z M547.3,349.8 L545.6,354 L545.8,351.6Z M545.9,351.4 L544.7,354.3 L544.4,353.4Z M544.6,353.2 L543.9,354.8 L543.3,355.2Z M576,349 Q565.5,321.8 556.9,347.8 Q565.5,327.8 576,354Z M573.9,346.3 L571,353.3 L572.9,344.3Z M573,344.4 L569.7,352.4 L572,342.7Z M572.1,342.8 L568.4,351.6 L571.1,341.3Z M571.2,341.4 L567.2,350.9 L570.2,340.1Z M570.3,340.2 L566.1,350.2 L569.3,339.1Z M569.4,339.2 L565,349.6 L568.4,338.3Z M568.5,338.4 L564,349.1 L567.5,337.7Z M567.6,337.7 L563.1,348.5 L566.6,337.3Z M566.7,337.3 L562.2,348.1 L565.8,337.1Z M565.9,337.1 L561.4,347.7 L564.9,337.1Z M565,337.1 L560.7,347.3 L564.1,337.3Z M564.2,337.3 L560.1,346.9 L563.2,337.7Z M563.3,337.6 L559.5,346.7 L562.4,338.3Z M562.5,338.2 L559,346.5 L561.6,339.1Z M561.7,339 L558.6,346.4 L560.8,340.1Z M560.8,339.9 L558.2,346.3 L559.9,341.3Z M560,341.1 L557.8,346.4 L559.1,342.7Z M559.2,342.5 L557.5,346.6 L558.4,344.2Z M558.4,344.1 L557.2,347 L557.6,346Z M557.7,345.8 L557,347.5 L556.9,347.8Z M576,349 Q574.3,321.3 572.9,345.2 Q574.3,327.3 576,354Z M575.7,346.1 L572.7,353.1 L575.5,344.1Z M575.5,344.3 L572.2,352.2 L575.3,342.4Z M575.4,342.6 L571.7,351.3 L575.2,340.9Z M575.2,341.1 L571.2,350.5 L575.1,339.6Z M575.1,339.8 L570.9,349.8 L574.9,338.5Z M574.9,338.7 L570.5,349.1 L574.8,337.7Z M574.8,337.7 L570.3,348.4 L574.6,337Z M574.6,337 L570.1,347.8 L574.5,336.4Z M574.5,336.5 L570,347.2 L574.3,336.1Z M574.4,336.2 L569.9,346.7 L574.2,336Z M574.2,336 L569.9,346.2 L574.1,336.1Z M574.1,336.1 L570,345.8 L573.9,336.3Z M574,336.3 L570.2,345.4 L573.8,336.8Z M573.8,336.7 L570.3,345 L573.7,337.5Z M573.7,337.4 L570.6,344.8 L573.5,338.3Z M573.6,338.2 L570.9,344.6 L573.4,339.3Z M573.4,339.2 L571.2,344.5 L573.3,340.6Z M573.3,340.4 L571.6,344.5 L573.2,342Z M573.2,341.8 L571.9,344.7 L573,343.6Z M573,343.4 L572.4,345 L572.9,345.2Z M576,349 Q583.2,320.9 589.2,346.3 Q583.2,326.9 576,354Z M577.4,346.1 L580.4,353.1 L578.1,344Z M578.1,344.2 L581.4,352.1 L578.8,342.3Z M578.7,342.5 L582.4,351.3 L579.4,340.8Z M579.3,341 L583.3,350.5 L580,339.6Z M580,339.7 L584.2,349.7 L580.6,338.5Z M580.6,338.6 L585,349 L581.3,337.6Z M581.2,337.7 L585.7,348.4 L581.9,337Z M581.8,337 L586.3,347.8 L582.5,336.5Z M582.4,336.5 L586.9,347.3 L583.1,336.2Z M583,336.2 L587.4,346.8 L583.6,336.2Z M583.6,336.1 L587.9,346.3 L584.2,336.3Z M584.2,336.3 L588.2,345.9 L584.8,336.6Z M584.7,336.6 L588.5,345.6 L585.4,337.1Z M585.3,337.1 L588.8,345.4 L585.9,337.9Z M585.9,337.8 L589,345.2 L586.5,338.8Z M586.4,338.7 L589.1,345.1 L587.1,339.9Z M587,339.8 L589.2,345.1 L587.6,341.3Z M587.6,341.1 L589.3,345.2 L588.2,342.8Z M588.1,342.6 L589.3,345.5 L588.7,344.5Z M588.6,344.3 L589.3,346 L589.2,346.3Z M576,349 Q592.4,326 605.8,352.4 Q592.4,332 576,354Z M579.2,347 L582.2,354.1 L580.8,345.4Z M580.7,345.6 L584,353.5 L582.3,344.1Z M582.1,344.3 L585.8,353 L583.7,343Z M583.5,343.2 L587.5,352.6 L585.1,342.1Z M584.9,342.2 L589.1,352.2 L586.5,341.4Z M586.3,341.5 L590.7,351.9 L587.9,340.9Z M587.7,340.9 L592.2,351.6 L589.2,340.5Z M589.1,340.5 L593.6,351.3 L590.6,340.3Z M590.4,340.4 L595,351.1 L591.9,340.4Z M591.8,340.3 L596.2,350.9 L593.3,340.6Z M593.1,340.5 L597.4,350.7 L594.6,340.9Z M594.4,340.9 L598.5,350.6 L595.9,341.5Z M595.7,341.4 L599.5,350.5 L597.2,342.3Z M597,342.2 L600.5,350.4 L598.5,343.2Z M598.3,343.1 L601.4,350.5 L599.7,344.3Z M599.6,344.2 L602.3,350.6 L601,345.6Z M600.9,345.5 L603.1,350.8 L602.3,347.1Z M602.1,346.9 L603.8,351.1 L603.5,348.8Z M603.3,348.6 L604.6,351.5 L604.7,350.6Z M604.6,350.4 L605.3,352.1 L605.8,352.4Z M576,349 Q595.4,339.5 611.2,361.5 Q595.4,345.5 576,354Z M579.8,349.6 L582.8,356.6 L581.7,349.1Z M581.5,349.1 L584.9,357.1 L583.4,348.7Z M583.2,348.8 L586.9,357.5 L585.1,348.5Z M584.9,348.5 L588.9,358 L586.8,348.4Z M586.6,348.4 L590.8,358.4 L588.4,348.4Z M588.2,348.4 L592.6,358.8 L590,348.5Z M589.8,348.5 L594.3,359.2 L591.6,348.7Z M591.5,348.7 L596,359.5 L593.3,349Z M593.1,349 L597.6,359.7 L594.8,349.5Z M594.7,349.4 L599.1,360 L596.4,350Z M596.2,350 L600.5,360.1 L598,350.7Z M597.8,350.6 L601.9,360.3 L599.5,351.5Z M599.3,351.4 L603.1,360.4 L601.1,352.3Z M600.9,352.2 L604.4,360.5 L602.6,353.3Z M602.4,353.2 L605.5,360.6 L604.1,354.5Z M603.9,354.3 L606.6,360.7 L605.6,355.7Z M605.4,355.5 L607.6,360.8 L607,357Z M606.9,356.9 L608.6,361 L608.5,358.4Z M608.3,358.3 L609.6,361.2 L609.9,360Z M609.8,359.8 L610.5,361.5 L611.2,361.5Z M576,349 Q591.8,352.3 604.6,367.8 Q591.8,358.3 576,354Z M579.1,351.9 L582.1,359 L580.7,352.5Z M580.5,352.4 L583.8,360.4 L582,353Z M581.9,352.9 L585.6,361.7 L583.4,353.5Z M583.2,353.5 L587.2,362.9 L584.7,354.1Z M584.6,354.1 L588.8,364.1 L586.1,354.7Z M585.9,354.7 L590.3,365.1 L587.4,355.4Z M587.3,355.3 L591.8,366 L588.7,356.1Z M588.6,356 L593.1,366.8 L590,356.8Z M589.9,356.7 L594.4,367.4 L591.3,357.5Z M591.2,357.4 L595.6,368 L592.6,358.3Z M592.5,358.2 L596.7,368.4 L593.9,359.1Z M593.7,359 L597.8,368.7 L595.1,360Z M595,359.9 L598.8,368.9 L596.4,360.9Z M596.2,360.8 L599.7,369 L597.6,361.8Z M597.5,361.7 L600.6,369 L598.8,362.7Z M598.7,362.6 L601.4,369 L600,363.7Z M599.9,363.6 L602.1,368.9 L601.2,364.7Z M601.1,364.6 L602.8,368.7 L602.4,365.8Z M602.3,365.6 L603.5,368.5 L603.6,366.8Z M603.5,366.7 L604.2,368.3 L604.6,367.8Z M576,349 Q560.4,339.3 547.6,358.4 Q560.4,345.3 576,354Z M572.9,349.5 L570,356.5 L571.4,349Z M571.5,349 L568.2,356.9 L570,348.6Z M570.2,348.6 L566.5,357.4 L568.7,348.3Z M568.8,348.3 L564.8,357.7 L567.3,348.1Z M567.5,348.1 L563.3,358.1 L566,348Z M566.2,348 L561.8,358.4 L564.7,348Z M564.8,348 L560.3,358.6 L563.4,348.1Z M563.5,348 L559,358.8 L562.1,348.3Z M562.2,348.2 L557.7,359 L560.8,348.6Z M561,348.5 L556.5,359.1 L559.6,349Z M559.7,348.9 L555.4,359.1 L558.3,349.5Z M558.4,349.4 L554.4,359.1 L557,350.1Z M557.2,350 L553.4,359.1 L555.8,350.8Z M555.9,350.7 L552.5,359 L554.6,351.6Z M554.7,351.5 L551.6,358.9 L553.4,352.5Z M553.5,352.4 L550.8,358.8 L552.2,353.5Z M552.3,353.4 L550.1,358.7 L551,354.6Z M551.1,354.5 L549.4,358.6 L549.8,355.8Z M549.9,355.7 L548.7,358.6 L548.6,357.1Z M548.8,357 L548.1,358.6 L547.6,358.4Z " Fill="#12030C" />
<Path Data="M594.04,455 Q595.1,412.1 588,377 L593,377 Q597.6,416 597.96,455Z" Fill="#12030C" />
<Path Data="F1 M590,375 Q574.7,369 562.3,386.3 Q574.7,375 590,380Z M587,376.2 L584.7,381.7 L585.5,375.9Z M585.6,376 L583,382.1 L584.2,375.8Z M584.3,375.8 L581.4,382.6 L582.8,375.7Z M583,375.7 L579.9,383.1 L581.5,375.7Z M581.7,375.7 L578.4,383.5 L580.2,375.8Z M580.4,375.8 L577,383.9 L579,376Z M579.1,376 L575.6,384.3 L577.7,376.2Z M577.8,376.2 L574.3,384.6 L576.4,376.5Z M576.6,376.5 L573,384.9 L575.2,376.9Z M575.3,376.9 L571.9,385.1 L573.9,377.4Z M574.1,377.4 L570.7,385.3 L572.7,378Z M572.8,377.9 L569.7,385.4 L571.5,378.6Z M571.6,378.5 L568.7,385.6 L570.3,379.3Z M570.4,379.2 L567.7,385.7 L569.1,380.1Z M569.2,380 L566.8,385.8 L567.9,381Z M568,380.9 L565.9,385.8 L566.7,381.9Z M566.9,381.8 L565.1,385.9 L565.6,382.9Z M565.7,382.8 L564.3,386 L564.4,384Z M564.5,383.9 L563.6,386.2 L563.3,385.2Z M563.4,385.1 L562.9,386.4 L562.3,386.3Z M590,375 Q576,359.7 564.5,380.2 Q576,365.7 590,380Z M587.2,374.5 L584.9,379.9 L585.9,373.4Z M586,373.5 L583.4,379.7 L584.6,372.6Z M584.8,372.7 L581.9,379.5 L583.4,372Z M583.6,372.1 L580.5,379.4 L582.2,371.5Z M582.4,371.5 L579.1,379.3 L581,371Z M581.2,371.1 L577.8,379.2 L579.9,370.8Z M580,370.8 L576.5,379.1 L578.7,370.6Z M578.8,370.6 L575.3,379 L577.5,370.6Z M577.7,370.6 L574.1,379 L576.4,370.7Z M576.5,370.7 L573.1,378.9 L575.2,371Z M575.4,370.9 L572,378.8 L574.1,371.3Z M574.2,371.3 L571.1,378.8 L573,371.8Z M573.1,371.8 L570.2,378.8 L571.9,372.4Z M572,372.4 L569.3,378.8 L570.8,373.2Z M570.9,373.1 L568.5,378.8 L569.7,374.1Z M569.8,374 L567.7,378.9 L568.6,375.1Z M568.7,375 L567,379.1 L567.6,376.2Z M567.7,376.1 L566.3,379.3 L566.5,377.5Z M566.6,377.3 L565.7,379.6 L565.5,378.9Z M565.6,378.7 L565,380 L564.5,380.2Z M590,375 Q581.8,353.7 575.1,374.5 Q581.8,359.7 590,380Z M588.4,373.3 L586.1,378.8 L587.6,371.8Z M587.7,371.9 L585.1,378.1 L586.9,370.5Z M586.9,370.6 L584.1,377.5 L586.2,369.4Z M586.2,369.5 L583.1,376.9 L585.5,368.5Z M585.5,368.6 L582.3,376.4 L584.8,367.7Z M584.8,367.8 L581.4,375.9 L584.1,367.1Z M584.1,367.2 L580.7,375.5 L583.4,366.6Z M583.5,366.7 L579.9,375.1 L582.7,366.3Z M582.8,366.4 L579.3,374.7 L582,366.2Z M582.1,366.2 L578.7,374.4 L581.4,366.2Z M581.5,366.2 L578.1,374.1 L580.7,366.3Z M580.8,366.3 L577.6,373.8 L580.1,366.6Z M580.1,366.6 L577.2,373.6 L579.4,367.1Z M579.5,367 L576.8,373.5 L578.8,367.7Z M578.8,367.6 L576.4,373.4 L578.1,368.5Z M578.2,368.4 L576.1,373.4 L577.5,369.4Z M577.6,369.3 L575.9,373.4 L576.9,370.5Z M577,370.4 L575.6,373.6 L576.3,371.7Z M576.3,371.6 L575.4,373.9 L575.7,373.1Z M575.7,373 L575.2,374.2 L575.1,374.5Z M590,375 Q588.7,353.2 587.6,372.5 Q588.7,359.2 590,380Z M589.7,373.2 L587.4,378.7 L589.6,371.6Z M589.6,371.8 L587,377.9 L589.5,370.3Z M589.5,370.4 L586.6,377.3 L589.4,369.2Z M589.4,369.3 L586.3,376.6 L589.3,368.2Z M589.3,368.3 L586,376.1 L589.2,367.3Z M589.2,367.4 L585.8,375.5 L589,366.6Z M589.1,366.7 L585.6,375 L588.9,366.1Z M588.9,366.1 L585.4,374.5 L588.8,365.7Z M588.8,365.7 L585.3,374.1 L588.7,365.4Z M588.7,365.5 L585.3,373.7 L588.6,365.3Z M588.6,365.3 L585.3,373.3 L588.5,365.4Z M588.5,365.4 L585.3,372.9 L588.4,365.6Z M588.4,365.6 L585.5,372.6 L588.3,366Z M588.3,365.9 L585.6,372.3 L588.2,366.5Z M588.2,366.4 L585.8,372.1 L588.1,367.1Z M588.1,367 L586,372 L588,367.9Z M588,367.8 L586.3,371.9 L587.9,368.9Z M587.9,368.8 L586.5,372 L587.8,370Z M587.8,369.9 L586.8,372.1 L587.7,371.2Z M587.7,371.1 L587.2,372.4 L587.6,372.5Z M590,375 Q595.6,352.9 600.2,373.3 Q595.6,358.9 590,380Z M591.1,373.2 L593.4,378.6 L591.7,371.5Z M591.6,371.7 L594.2,377.9 L592.2,370.2Z M592.1,370.4 L595,377.2 L592.6,369.1Z M592.6,369.2 L595.7,376.6 L593.1,368.1Z M593.1,368.2 L596.3,376 L593.6,367.3Z M593.6,367.4 L597,375.5 L594.1,366.6Z M594,366.7 L597.5,375 L594.6,366.1Z M594.5,366.1 L598,374.5 L595,365.7Z M595,365.7 L598.5,374.1 L595.5,365.5Z M595.4,365.5 L598.9,373.7 L595.9,365.5Z M595.9,365.4 L599.2,373.4 L596.4,365.6Z M596.3,365.5 L599.5,373.1 L596.8,365.8Z M596.8,365.8 L599.8,372.8 L597.3,366.2Z M597.2,366.2 L599.9,372.6 L597.7,366.8Z M597.7,366.7 L600.1,372.5 L598.2,367.5Z M598.1,367.4 L600.2,372.4 L598.6,368.4Z M598.6,368.3 L600.3,372.4 L599,369.4Z M599,369.3 L600.3,372.5 L599.5,370.6Z M599.4,370.5 L600.4,372.7 L599.9,372Z M599.8,371.8 L600.4,373.1 L600.2,373.3Z M590,375 Q602.7,356.9 613.2,378.1 Q602.7,362.9 590,380Z M592.5,373.9 L594.8,379.4 L593.8,372.7Z M593.6,372.8 L596.2,379 L594.9,371.7Z M594.8,371.8 L597.6,378.6 L596,370.8Z M595.9,370.9 L599,378.3 L597.1,370.1Z M597,370.2 L600.2,378 L598.2,369.5Z M598,369.6 L601.4,377.7 L599.2,369.1Z M599.1,369.2 L602.6,377.5 L600.3,368.8Z M600.2,368.9 L603.7,377.3 L601.3,368.7Z M601.2,368.7 L604.7,377.1 L602.4,368.7Z M602.3,368.7 L605.7,376.9 L603.4,368.9Z M603.3,368.9 L606.6,376.8 L604.5,369.2Z M604.3,369.1 L607.5,376.7 L605.5,369.6Z M605.4,369.6 L608.3,376.6 L606.5,370.2Z M606.4,370.1 L609.1,376.6 L607.5,370.9Z M607.4,370.8 L609.8,376.6 L608.5,371.8Z M608.4,371.7 L610.4,376.7 L609.4,372.8Z M609.3,372.7 L611.1,376.8 L610.4,374Z M610.3,373.8 L611.7,377 L611.4,375.3Z M611.3,375.1 L612.2,377.4 L612.3,376.7Z M612.2,376.6 L612.8,377.8 L613.2,378.1Z M590,375 Q605.1,367.4 617.4,385.2 Q605.1,373.4 590,380Z M593,375.9 L595.3,381.3 L594.5,375.5Z M594.3,375.5 L596.9,381.7 L595.8,375.2Z M595.6,375.3 L598.5,382.1 L597.1,375.1Z M596.9,375.1 L600,382.4 L598.4,375Z M598.2,375 L601.5,382.8 L599.6,375Z M599.5,375 L602.9,383.1 L600.9,375Z M600.8,375 L604.3,383.3 L602.2,375.2Z M602,375.2 L605.6,383.6 L603.4,375.5Z M603.3,375.4 L606.8,383.8 L604.7,375.8Z M604.5,375.8 L608,384 L605.9,376.2Z M605.7,376.2 L609.1,384.1 L607.1,376.8Z M607,376.7 L610.1,384.2 L608.3,377.4Z M608.2,377.3 L611.1,384.3 L609.5,378Z M609.4,378 L612.1,384.4 L610.7,378.8Z M610.5,378.7 L612.9,384.5 L611.8,379.7Z M611.7,379.6 L613.8,384.5 L613,380.6Z M612.9,380.5 L614.6,384.6 L614.1,381.7Z M614,381.6 L615.4,384.8 L615.3,382.8Z M615.1,382.7 L616.1,384.9 L616.4,384Z M616.3,383.9 L616.8,385.1 L617.4,385.2Z M590,375 Q602.3,377.3 612.3,390.1 Q602.3,383.3 590,380Z M592.4,377.7 L594.7,383.2 L593.6,378.1Z M593.5,378.1 L596.1,384.3 L594.7,378.5Z M594.6,378.5 L597.4,385.3 L595.8,379Z M595.6,378.9 L598.7,386.3 L596.8,379.4Z M596.7,379.4 L600,387.2 L597.8,379.9Z M597.7,379.8 L601.1,388 L598.9,380.4Z M598.8,380.4 L602.3,388.7 L599.9,380.9Z M599.8,380.9 L603.3,389.3 L600.9,381.5Z M600.8,381.4 L604.3,389.8 L601.9,382.1Z M601.8,382 L605.3,390.2 L602.9,382.7Z M602.8,382.6 L606.1,390.5 L603.9,383.3Z M603.8,383.2 L607,390.8 L604.9,384Z M604.8,383.9 L607.7,390.9 L605.8,384.7Z M605.7,384.6 L608.4,391 L606.8,385.4Z M606.7,385.3 L609.1,391 L607.8,386.1Z M607.7,386 L609.7,391 L608.7,386.9Z M608.6,386.8 L610.3,390.9 L609.6,387.7Z M609.5,387.6 L610.9,390.8 L610.6,388.5Z M610.5,388.4 L611.4,390.6 L611.5,389.3Z M611.4,389.2 L611.9,390.5 L612.3,390.1Z M590,375 Q577.9,367.2 567.9,382.7 Q577.9,373.2 590,380Z M587.6,375.8 L585.3,381.3 L586.4,375.4Z M586.5,375.4 L583.9,381.6 L585.3,375.1Z M585.5,375.1 L582.6,381.9 L584.3,374.9Z M584.4,374.9 L581.3,382.2 L583.3,374.7Z M583.4,374.7 L580.1,382.5 L582.2,374.6Z M582.3,374.6 L578.9,382.8 L581.2,374.6Z M581.3,374.6 L577.8,382.9 L580.2,374.7Z M580.3,374.7 L576.8,383.1 L579.2,374.9Z M579.3,374.9 L575.8,383.2 L578.2,375.1Z M578.3,375.1 L574.9,383.3 L577.2,375.4Z M577.3,375.4 L574,383.3 L576.2,375.8Z M576.3,375.8 L573.2,383.3 L575.3,376.3Z M575.4,376.2 L572.4,383.3 L574.3,376.8Z M574.4,376.8 L571.7,383.2 L573.3,377.5Z M573.5,377.4 L571,383.1 L572.4,378.2Z M572.5,378.1 L570.4,383 L571.5,378.9Z M571.6,378.9 L569.8,383 L570.5,379.8Z M570.7,379.7 L569.3,382.9 L569.6,380.7Z M569.7,380.6 L568.8,382.9 L568.7,381.8Z M568.8,381.6 L568.3,382.9 L567.9,382.7Z " Fill="#12030C" />
<Path Data="M1007.76,455 Q1011.2,405.5 1016,365 L1021,365 Q1014.1,410 1012.24,455Z" Fill="#12030C" />
<Path Data="F1 M1018,363 Q1000.6,356.3 986.3,375.7 Q1000.6,362.3 1018,368Z M1014.5,364.1 L1011.9,370.3 L1012.8,363.8Z M1013,363.8 L1010,370.9 L1011.3,363.6Z M1011.5,363.6 L1008.2,371.4 L1009.8,363.5Z M1010,363.5 L1006.5,371.9 L1008.3,363.5Z M1008.5,363.5 L1004.7,372.4 L1006.8,363.6Z M1007,363.6 L1003.1,372.9 L1005.4,363.8Z M1005.5,363.8 L1001.5,373.3 L1003.9,364.1Z M1004.1,364.1 L1000,373.7 L1002.5,364.5Z M1002.6,364.4 L998.6,374 L1001,364.9Z M1001.2,364.9 L997.3,374.2 L999.6,365.5Z M999.8,365.4 L996,374.5 L998.2,366.1Z M998.4,366 L994.8,374.6 L996.8,366.8Z M997,366.7 L993.6,374.8 L995.5,367.6Z M995.6,367.5 L992.5,374.9 L994.1,368.5Z M994.2,368.4 L991.5,375 L992.7,369.5Z M992.9,369.4 L990.5,375.1 L991.4,370.6Z M991.5,370.5 L989.6,375.2 L990.1,371.8Z M990.2,371.7 L988.7,375.3 L988.8,373.1Z M988.9,372.9 L987.8,375.5 L987.5,374.4Z M987.6,374.2 L987,375.7 L986.3,375.7Z M1018,363 Q1002,345.7 988.9,368.7 Q1002,351.7 1018,368Z M1014.8,362.1 L1012.2,368.3 L1013.3,360.9Z M1013.4,361 L1010.5,368.1 L1011.9,360Z M1012,360.1 L1008.8,367.9 L1010.5,359.3Z M1010.6,359.3 L1007.1,367.8 L1009.1,358.7Z M1009.3,358.7 L1005.5,367.6 L1007.8,358.2Z M1007.9,358.2 L1004,367.5 L1006.4,357.9Z M1006.6,357.9 L1002.6,367.4 L1005.1,357.7Z M1005.2,357.7 L1001.2,367.3 L1003.7,357.7Z M1003.9,357.7 L999.9,367.2 L1002.4,357.8Z M1002.6,357.8 L998.6,367.2 L1001.1,358.1Z M1001.3,358.1 L997.5,367.1 L999.8,358.5Z M1000,358.5 L996.4,367.1 L998.6,359.1Z M998.7,359 L995.3,367 L997.3,359.8Z M997.4,359.7 L994.4,367.1 L996,360.6Z M996.2,360.5 L993.4,367.1 L994.8,361.7Z M994.9,361.5 L992.6,367.2 L993.6,362.8Z M993.7,362.7 L991.7,367.4 L992.4,364.1Z M992.5,364 L990.9,367.6 L991.1,365.6Z M991.3,365.4 L990.2,368 L990,367.2Z M990.1,367 L989.5,368.4 L988.9,368.7Z M1018,363 Q1008.7,338.8 1001,362.1 Q1008.7,344.8 1018,368Z M1016.1,360.8 L1013.5,367 L1015.2,359Z M1015.3,359.2 L1012.4,366.2 L1014.4,357.6Z M1014.5,357.7 L1011.2,365.5 L1013.6,356.4Z M1013.7,356.5 L1010.2,364.9 L1012.8,355.3Z M1012.9,355.4 L1009.2,364.3 L1012,354.4Z M1012.1,354.5 L1008.2,363.8 L1011.2,353.7Z M1011.3,353.8 L1007.3,363.3 L1010.4,353.2Z M1010.5,353.2 L1006.5,362.8 L1009.7,352.8Z M1009.8,352.8 L1005.7,362.4 L1008.9,352.6Z M1009,352.6 L1005.1,362 L1008.1,352.6Z M1008.2,352.6 L1004.4,361.7 L1007.4,352.8Z M1007.5,352.8 L1003.9,361.4 L1006.6,353.2Z M1006.7,353.1 L1003.4,361.2 L1005.9,353.7Z M1006,353.6 L1002.9,361 L1005.2,354.4Z M1005.3,354.3 L1002.5,360.9 L1004.4,355.3Z M1004.5,355.2 L1002.1,360.8 L1003.7,356.3Z M1003.8,356.2 L1001.8,360.9 L1003,357.6Z M1003.1,357.4 L1001.6,361.1 L1002.3,359Z M1002.4,358.8 L1001.3,361.4 L1001.6,360.6Z M1001.7,360.4 L1001.1,361.8 L1001,362.1Z M1018,363 Q1016.5,338.2 1015.3,359.8 Q1016.5,344.2 1018,368Z M1017.7,360.7 L1015.1,366.9 L1017.6,358.8Z M1017.6,359 L1014.6,366.1 L1017.4,357.3Z M1017.4,357.5 L1014.2,365.3 L1017.3,356Z M1017.3,356.2 L1013.8,364.6 L1017.2,354.9Z M1017.2,355 L1013.4,363.9 L1017,353.9Z M1017,354 L1013.2,363.3 L1016.9,353.1Z M1016.9,353.2 L1012.9,362.7 L1016.8,352.5Z M1016.8,352.6 L1012.8,362.2 L1016.7,352.1Z M1016.7,352.1 L1012.7,361.7 L1016.5,351.8Z M1016.5,351.8 L1012.6,361.2 L1016.4,351.7Z M1016.4,351.7 L1012.6,360.7 L1016.3,351.7Z M1016.3,351.7 L1012.7,360.3 L1016.2,352Z M1016.2,351.9 L1012.8,360 L1016,352.4Z M1016.1,352.3 L1013,359.7 L1015.9,353Z M1015.9,352.9 L1013.2,359.4 L1015.8,353.7Z M1015.8,353.6 L1013.4,359.3 L1015.7,354.6Z M1015.7,354.5 L1013.7,359.2 L1015.6,355.7Z M1015.6,355.6 L1014.1,359.3 L1015.5,357Z M1015.5,356.8 L1014.4,359.4 L1015.4,358.4Z M1015.4,358.3 L1014.8,359.7 L1015.3,359.8Z M1018,363 Q1024.4,337.9 1029.7,360.8 Q1024.4,343.9 1018,368Z M1019.3,360.6 L1021.9,366.9 L1019.9,358.8Z M1019.8,358.9 L1022.8,366 L1020.5,357.3Z M1020.4,357.4 L1023.7,365.2 L1021,356Z M1021,356.1 L1024.5,364.5 L1021.6,354.8Z M1021.5,355 L1025.3,363.9 L1022.1,353.9Z M1022.1,354 L1026,363.3 L1022.7,353.1Z M1022.6,353.2 L1026.6,362.7 L1023.2,352.5Z M1023.1,352.6 L1027.2,362.2 L1023.7,352.1Z M1023.7,352.1 L1027.7,361.7 L1024.3,351.9Z M1024.2,351.9 L1028.1,361.3 L1024.8,351.8Z M1024.7,351.8 L1028.5,360.9 L1025.3,351.9Z M1025.3,351.9 L1028.9,360.5 L1025.8,352.2Z M1025.8,352.2 L1029.1,360.2 L1026.3,352.7Z M1026.3,352.6 L1029.4,360 L1026.8,353.3Z M1026.8,353.3 L1029.5,359.8 L1027.3,354.2Z M1027.3,354.1 L1029.7,359.7 L1027.8,355.2Z M1027.8,355.1 L1029.8,359.8 L1028.3,356.4Z M1028.3,356.2 L1029.8,359.9 L1028.8,357.7Z M1028.8,357.6 L1029.8,360.1 L1029.3,359.3Z M1029.2,359.1 L1029.8,360.5 L1029.7,360.8Z M1018,363 Q1032.6,342.4 1044.5,366.3 Q1032.6,348.4 1018,368Z M1020.9,361.5 L1023.5,367.7 L1022.3,360Z M1022.2,360.2 L1025.1,367.2 L1023.6,358.9Z M1023.4,359 L1026.7,366.8 L1024.8,357.9Z M1024.7,358 L1028.2,366.4 L1026.1,357.1Z M1025.9,357.2 L1029.7,366.1 L1027.3,356.5Z M1027.2,356.5 L1031.1,365.8 L1028.5,356Z M1028.4,356 L1032.4,365.5 L1029.8,355.7Z M1029.6,355.7 L1033.7,365.3 L1031,355.5Z M1030.8,355.5 L1034.9,365.1 L1032.2,355.5Z M1032,355.5 L1036,364.9 L1033.3,355.7Z M1033.2,355.7 L1037,364.7 L1034.5,356.1Z M1034.4,356 L1038,364.6 L1035.7,356.6Z M1035.6,356.5 L1038.9,364.5 L1036.8,357.2Z M1036.7,357.1 L1039.8,364.5 L1038,358.1Z M1037.9,358 L1040.6,364.5 L1039.1,359.1Z M1039,358.9 L1041.4,364.6 L1040.2,360.2Z M1040.1,360.1 L1042.1,364.8 L1041.3,361.5Z M1041.2,361.4 L1042.8,365.1 L1042.4,363Z M1042.3,362.9 L1043.4,365.4 L1043.5,364.7Z M1043.4,364.5 L1044,365.9 L1044.5,366.3Z M1018,363 Q1035.2,354.4 1049.3,374.3 Q1035.2,360.4 1018,368Z M1021.4,363.7 L1024,370 L1023.1,363.3Z M1022.9,363.3 L1025.9,370.4 L1024.6,363Z M1024.4,363 L1027.7,370.8 L1026.1,362.8Z M1025.9,362.8 L1029.5,371.2 L1027.6,362.7Z M1027.4,362.7 L1031.1,371.6 L1029,362.7Z M1028.9,362.7 L1032.8,371.9 L1030.5,362.8Z M1030.3,362.7 L1034.3,372.2 L1031.9,363Z M1031.7,362.9 L1035.8,372.5 L1033.3,363.2Z M1033.2,363.2 L1037.2,372.8 L1034.7,363.6Z M1034.6,363.6 L1038.5,373 L1036.1,364.1Z M1036,364.1 L1039.8,373.1 L1037.5,364.7Z M1037.4,364.6 L1041,373.3 L1038.9,365.4Z M1038.8,365.3 L1042.1,373.4 L1040.3,366.2Z M1040.1,366.1 L1043.2,373.5 L1041.6,367.1Z M1041.5,367 L1044.2,373.5 L1043,368.1Z M1042.8,368 L1045.2,373.6 L1044.3,369.2Z M1044.1,369 L1046.1,373.7 L1045.6,370.3Z M1045.4,370.2 L1047,373.9 L1046.9,371.6Z M1046.7,371.5 L1047.8,374 L1048.2,373Z M1048,372.8 L1048.6,374.3 L1049.3,374.3Z M1018,363 Q1032,365.8 1043.5,380 Q1032,371.8 1018,368Z M1020.8,365.8 L1023.4,372.1 L1022.1,366.3Z M1022,366.3 L1025,373.3 L1023.4,366.8Z M1023.2,366.7 L1026.5,374.5 L1024.6,367.3Z M1024.4,367.2 L1028,375.6 L1025.8,367.8Z M1025.6,367.7 L1029.4,376.6 L1027,368.3Z M1026.8,368.3 L1030.7,377.5 L1028.1,368.9Z M1028,368.8 L1032,378.3 L1029.3,369.5Z M1029.2,369.4 L1033.2,379 L1030.5,370.1Z M1030.3,370.1 L1034.4,379.6 L1031.6,370.8Z M1031.5,370.7 L1035.4,380.1 L1032.8,371.5Z M1032.6,371.4 L1036.4,380.5 L1033.9,372.2Z M1033.8,372.1 L1037.4,380.7 L1035,373Z M1034.9,372.9 L1038.3,380.9 L1036.1,373.8Z M1036,373.7 L1039.1,381 L1037.2,374.6Z M1037.1,374.5 L1039.8,381 L1038.3,375.4Z M1038.2,375.3 L1040.6,381 L1039.4,376.3Z M1039.3,376.2 L1041.2,380.9 L1040.4,377.2Z M1040.3,377.1 L1041.9,380.8 L1041.5,378.1Z M1041.4,378 L1042.5,380.6 L1042.5,379.1Z M1042.4,379 L1043,380.4 L1043.5,380Z M1018,363 Q1004.1,354.3 992.8,371.5 Q1004.1,360.3 1018,368Z M1015.3,363.7 L1012.6,369.9 L1013.9,363.2Z M1014,363.2 L1011.1,370.3 L1012.7,362.8Z M1012.8,362.9 L1009.5,370.7 L1011.5,362.6Z M1011.6,362.6 L1008.1,371 L1010.3,362.4Z M1010.4,362.4 L1006.7,371.3 L1009.1,362.3Z M1009.2,362.3 L1005.4,371.6 L1008,362.3Z M1008.1,362.3 L1004.1,371.8 L1006.8,362.4Z M1006.9,362.4 L1002.9,372 L1005.6,362.6Z M1005.8,362.5 L1001.8,372.1 L1004.5,362.8Z M1004.6,362.8 L1000.7,372.2 L1003.4,363.2Z M1003.5,363.2 L999.7,372.2 L1002.3,363.6Z M1002.4,363.6 L998.8,372.2 L1001.2,364.2Z M1001.3,364.1 L997.9,372.2 L1000.1,364.8Z M1000.2,364.7 L997.1,372.1 L999,365.5Z M999.1,365.4 L996.3,372 L997.9,366.3Z M998,366.2 L995.6,371.9 L996.8,367.2Z M996.9,367.1 L995,371.8 L995.8,368.2Z M995.9,368.1 L994.3,371.8 L994.7,369.3Z M994.8,369.1 L993.8,371.7 L993.7,370.4Z M993.8,370.3 L993.2,371.7 L992.8,371.5Z " Fill="#12030C" />
<Rectangle Width="640" Height="740" IsHitTestVisible="False"><Rectangle.Fill><LinearGradientBrush StartPoint="0,0" EndPoint="1,0"><GradientStop Color="#D0050206" Offset="0"/><GradientStop Color="#70050206" Offset="0.55"/><GradientStop Color="#00050206" Offset="1"/></LinearGradientBrush></Rectangle.Fill></Rectangle></Canvas>
    <Border x:Name="Shade" Background="#E8080307" Visibility="Collapsed"/>

    <Grid>
      <Grid.RowDefinitions><RowDefinition Height="76"/><RowDefinition Height="*"/><RowDefinition Height="52"/></Grid.RowDefinitions>
      <!-- barra de titulo (arrastar, minimizar, fechar) e abas -->
      <Grid x:Name="TitleBar" Grid.Row="0" Background="Transparent">
        <StackPanel Orientation="Horizontal" Margin="38,20,0,0" VerticalAlignment="Top">
          <RadioButton x:Name="NavPlay" GroupName="nav" Style="{StaticResource Nav}" IsChecked="True"><TextBlock Text="Jogar" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavGraphics" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Gráficos" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavMods" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Mods" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavWins" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Conquistas" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavFiles" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Jogo e saves" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavFixes" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Correções" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavGuide" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Orientações" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavAbout" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Sobre" FontSize="14" FontWeight="SemiBold"/></RadioButton>
<!-- >>> SO-NO-ZIP -->
          <RadioButton x:Name="NavFriends" GroupName="nav" Style="{StaticResource Nav}"><TextBlock Text="Apoiadores" FontSize="14" FontWeight="SemiBold"/></RadioButton>
          <RadioButton x:Name="NavSupport" GroupName="nav" Style="{StaticResource Nav}" Visibility="Collapsed"><TextBlock Text="Apoie o projeto" FontSize="14" FontWeight="SemiBold"/></RadioButton>
<!-- <<< SO-NO-ZIP -->
        </StackPanel>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,12,12,0">
          <Button x:Name="UpdateBox" Cursor="Hand" Visibility="Collapsed" Margin="0,48,-84,-60" Panel.ZIndex="9">
            <Button.Template><ControlTemplate TargetType="Button">
              <Border x:Name="b" CornerRadius="8" Padding="14,6"><Border.Background><LinearGradientBrush EndPoint="1,1"><GradientStop Color="#FF8AD2"/><GradientStop Color="#FF1FA2" Offset="1"/></LinearGradientBrush></Border.Background><StackPanel>
                <TextBlock Text="{TemplateBinding Tag}" Foreground="#1B0313" FontWeight="Bold" FontSize="12.5"/><TextBlock Text="Clique para atualizar agora" Foreground="#4A0733" FontSize="11"/></StackPanel></Border>
              <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value=".88"/></Trigger></ControlTemplate.Triggers>
            </ControlTemplate></Button.Template>
          </Button>
          <Button x:Name="BtnMin" Style="{StaticResource WinBtn}"><TextBlock Text="&#xE921;" FontFamily="Segoe MDL2 Assets" FontSize="11"/></Button>
          <Button x:Name="BtnClose" Style="{StaticResource WinBtn}"><TextBlock Text="&#xE8BB;" FontFamily="Segoe MDL2 Assets" FontSize="11"/></Button>
        </StackPanel>
      </Grid>

      <!-- pagina Jogar: sem fundo, para o clique chegar ao sol -->
      <Grid x:Name="PagePlay" Grid.Row="1">
        <StackPanel HorizontalAlignment="Left" VerticalAlignment="Top" Margin="34,34,0,0" IsHitTestVisible="False">
          <Image x:Name="LogoImg" Width="470" Margin="-24,0,0,6" HorizontalAlignment="Left" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock x:Name="PlayHint" Margin="8,2,0,0" FontSize="17" Foreground="#F6E6F2" Text="A noite é sua. O sol só se põe quando você joga."/>
          <StackPanel Orientation="Horizontal" Margin="8,11,0,0"><Ellipse Width="9" Height="9" Fill="#FF1FA2" VerticalAlignment="Center"/><TextBlock x:Name="GpuLine" Foreground="#FFFFFF" FontSize="13.5" FontWeight="SemiBold" Margin="9,0,22,0"/><TextBlock Foreground="#CDBAC6" FontSize="13.5"><Run Text="Núcleo LVDK,"/><Run x:Name="VerRun" Text=""/></TextBlock><TextBlock x:Name="TimeLine" Foreground="#FF8AD2" FontSize="13.5" FontWeight="SemiBold" Margin="22,0,0,0"/></StackPanel>
        </StackPanel>
        <!-- ETAPA 74: aviso de placa -->
        <Border x:Name="GpuWarn" Background="#F01F0716" BorderBrush="#FF1FA2" BorderThickness="1" CornerRadius="10" Padding="16,11" Width="560" HorizontalAlignment="Left" VerticalAlignment="Bottom" Margin="40,0,0,206" Visibility="Collapsed">
          <StackPanel>
            <TextBlock x:Name="GpuWarnTitle" Text="Sua placa de vídeo não é suportada" FontSize="14.5" FontWeight="SemiBold" Foreground="#FF8AD2"/>
            <TextBlock x:Name="GpuWarnText" Style="{StaticResource Hint}"/>
            <TextBlock x:Name="GpuWarnMore" Style="{StaticResource Hint}"><Run Text="Outras versões do Larp, por placa: "/><Hyperlink x:Name="GpuWarnLink" NavigateUri="https://github.com/larpcity/larp/releases" Foreground="#FF8AD2">github.com/larpcity/larp/releases</Hyperlink></TextBlock>
          </StackPanel>
        </Border>
        <Border VerticalAlignment="Bottom" Margin="34,0,34,8" CornerRadius="16" Background="#F00D0409" BorderBrush="#59FF4FB8" BorderThickness="1" Padding="24,15,24,10">
          <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="1.35*"/><ColumnDefinition Width="1.12*"/><ColumnDefinition x:Name="PresetCol" Width="1.1*"/><ColumnDefinition Width=".84*"/></Grid.ColumnDefinitions>
            <StackPanel>
              <Grid><TextBlock Text="Geração de quadros" Foreground="#D9A6C4" FontSize="12.5" Height="26"/><StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,-4,2,0"><RadioButton x:Name="FgOn" GroupName="fg" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligada" FontSize="12" FontWeight="SemiBold"/></RadioButton><RadioButton x:Name="FgOff" GroupName="fg" Style="{StaticResource Switch}"><TextBlock Text="Desligada" FontSize="12" FontWeight="SemiBold"/></RadioButton></StackPanel></Grid>
              <Border Background="#59000000" CornerRadius="9" Padding="4"><UniformGrid x:Name="GenBox" Rows="1"><RadioButton x:Name="ModeDlss" GroupName="mode" Style="{StaticResource Seg}"><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="Super Motion"/><Border x:Name="DlssBadge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}"/></StackPanel></RadioButton><RadioButton x:Name="ModeNative" GroupName="mode" Style="{StaticResource Seg}"><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="DLSS nativo"/><Border x:Name="NativeBadge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" Visibility="Collapsed"/></StackPanel></RadioButton><RadioButton x:Name="ModeMvfg" GroupName="mode" Style="{StaticResource Seg}" Visibility="Collapsed"><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="MVFG"/><Border x:Name="MvfgBadge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}"/></StackPanel></RadioButton><RadioButton x:Name="ModeXess" GroupName="mode" Style="{StaticResource Seg}" Visibility="Collapsed"><TextBlock Text="XeSS"/></RadioButton><RadioButton x:Name="ModeFsr" GroupName="mode" Style="{StaticResource Seg}"><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="FSR 3"/><Border x:Name="FsrBadge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}" Visibility="Collapsed"/></StackPanel></RadioButton></UniformGrid></Border>
              <TextBlock x:Name="GenHint" Text="" Foreground="#BDA9B6" FontSize="12" Margin="2,9,0,0" TextWrapping="Wrap" Height="34"/>
            </StackPanel>
            <StackPanel Grid.Column="1" Margin="24,0,0,0"><Grid><TextBlock Text="Multiplicador" Foreground="#D9A6C4" FontSize="12.5" Height="26"/><TextBlock HorizontalAlignment="Right" Foreground="#A08A98" FontSize="11.5" Margin="0,1,4,0" Text="• recomendado"/></Grid><Border Background="#59000000" CornerRadius="9" Padding="4"><UniformGrid x:Name="MultPanel" Rows="1"><RadioButton GroupName="mult" Style="{StaticResource Seg}" Tag="2x"><TextBlock Text="2x"/></RadioButton><RadioButton GroupName="mult" Style="{StaticResource Seg}" Tag="3x"><TextBlock Text="3x"/></RadioButton><RadioButton GroupName="mult" Style="{StaticResource Seg}" Tag="4x"><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="4x"/><Border x:Name="Mult4Badge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}"/></StackPanel></RadioButton><RadioButton GroupName="mult" Style="{StaticResource Seg}" Tag="5x"><TextBlock Text="5x"/></RadioButton><RadioButton GroupName="mult" Style="{StaticResource Seg}" Tag="6x"><TextBlock Text="6x"/></RadioButton></UniformGrid></Border><TextBlock x:Name="MultHint" Text="" Foreground="#BDA9B6" FontSize="12" Margin="2,9,0,0" TextWrapping="Wrap" Height="34"/></StackPanel>
            <StackPanel x:Name="PresetBox" Grid.Column="2" Margin="24,0,0,0"><TextBlock Text="Estilo do Super Motion" Foreground="#D9A6C4" FontSize="12.5" Height="26"/><Border Background="#59000000" CornerRadius="9" Padding="4"><UniformGrid Rows="1"><RadioButton x:Name="PresetC" GroupName="preset" Style="{StaticResource Seg}" ToolTip="O movimento mais liso possível. Em troca, pode causar mais borrões nas bordas e em fios finos, e ghosting: rastros atrás do personagem, dos carros e de tudo que se move rápido."><TextBlock Text="Mais fluida"/></RadioButton><RadioButton x:Name="PresetA" GroupName="preset" Style="{StaticResource Seg}" ToolTip="Fios, bordas e personagem mais definidos, com menos borrões e menos ghosting (rastros). Em troca, o movimento fica um pouco menos liso."><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="Mais limpa"/><Border x:Name="PresetBadge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}"/></StackPanel></RadioButton></UniformGrid></Border><TextBlock x:Name="PresetHint" Text="" Foreground="#BDA9B6" FontSize="12" Margin="2,9,0,0" TextWrapping="Wrap" Height="34"/></StackPanel>
            <StackPanel Grid.Column="3" Margin="24,0,0,0"><TextBlock Text="Console" Foreground="#D9A6C4" FontSize="12.5" Height="26"/><Border Background="#59000000" CornerRadius="9" Padding="4"><UniformGrid Rows="1"><RadioButton x:Name="ConS" GroupName="console" Style="{StaticResource Seg}"><StackPanel Orientation="Horizontal" HorizontalAlignment="Center"><TextBlock Text="Series S"/><Border x:Name="ConBadge" Width="5" Height="5" CornerRadius="2.5" Margin="6,1,0,0" VerticalAlignment="Center" Background="{Binding Foreground, RelativeSource={RelativeSource AncestorType=RadioButton}}"/></StackPanel></RadioButton><RadioButton x:Name="ConX" GroupName="console" Style="{StaticResource Seg}"><TextBlock Text="Series X"/></RadioButton></UniformGrid></Border><TextBlock x:Name="ConHint" Text="" Foreground="#BDA9B6" FontSize="12" Margin="2,9,0,0" TextWrapping="Wrap" Height="34"/></StackPanel>
          </Grid>
        </Border>
      </Grid>

      <!-- pagina Mods -->
      <ScrollViewer x:Name="PageMods" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="38,0,16,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Mods" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/>
          <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,14" FontSize="13" Text="Extras feitos por nós, dentro do StivenLVDK. O Mod Menu começa desligado."/>
          <Border Style="{StaticResource Panel}" Padding="0"><Grid><Grid.ColumnDefinitions><ColumnDefinition Width="390"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border Background="#000000" CornerRadius="10,0,0,10"><Image x:Name="ModLogo" Width="370" RenderOptions.BitmapScalingMode="HighQuality"/></Border>
            <StackPanel Grid.Column="1" Margin="22,18,18,16">
              <Grid><TextBlock Text="LVDK Mod Menu" FontSize="21" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" VerticalAlignment="Center"/><StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center"><RadioButton x:Name="ModOff" GroupName="Mod" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Desligado" FontSize="12" FontWeight="SemiBold"/></RadioButton><RadioButton x:Name="ModOn" GroupName="Mod" Style="{StaticResource Switch}"><TextBlock Text="Ligado" FontSize="12" FontWeight="SemiBold"/></RadioButton></StackPanel></Grid>
              <TextBlock x:Name="ModHint" Style="{StaticResource Hint}" FontSize="13" Margin="0,8,0,12" Text="Um menu dentro do jogo para voar, ir a qualquer ponto do mapa, trazer carros, barcos e aviões, ter dinheiro e vida infinita e mudar o clima e a hora. Só para o modo história."/>
              <WrapPanel><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Jogador" FontSize="12.5"/></Border><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Polícia" FontSize="12.5"/></Border><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Clima" FontSize="12.5"/></Border><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Hora do dia" FontSize="12.5"/></Border><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Trânsito" FontSize="12.5"/></Border><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Pedestres" FontSize="12.5"/></Border><Border Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="11,5" Margin="0,0,7,7"><TextBlock Text="Veículo" FontSize="12.5"/></Border></WrapPanel>
              <Border BorderBrush="#3A1A2C" BorderThickness="0,1,0,0" Margin="0,8,0,0" Padding="0,12,0,0"><Grid><TextBlock Text="Tecla para abrir no jogo" FontSize="13" VerticalAlignment="Center"/><Border HorizontalAlignment="Right" Background="#2E0A20" BorderBrush="#7A1552" BorderThickness="1" CornerRadius="7" Padding="14,5"><TextBlock Text="F6" FontSize="14" FontWeight="Bold" Foreground="#FF8AD2"/></Border></Grid></Border>
            </StackPanel></Grid></Border>
          <Grid Margin="0,12,0,0"><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
            <Border Style="{StaticResource Panel}" Padding="16,12" Margin="0,0,6,0"><StackPanel><TextBlock Text="Cópia do save" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,4"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="12.5" Text="O launcher guarda uma cópia do seu save antes de abrir o jogo com o Mod Menu."/></StackPanel></Border>
            <Grid Grid.Column="1"><Border Style="{StaticResource Panel}" Padding="16,12" Margin="6,0"><StackPanel><TextBlock Text="Desligado não faz nada" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,4"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="12.5" Text="Com o botão desligado, o jogo abre igual a sempre."/></StackPanel></Border></Grid>
            <Grid Grid.Column="2"><Border Style="{StaticResource Panel}" Padding="16,12" Margin="6,0,0,0"><StackPanel><TextBlock Text="Evite nas missões" FontSize="14" FontWeight="SemiBold" Margin="0,0,0,4"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="12.5" Text="Mudar clima, hora ou vida no meio de uma missão pode atrapalhar a missão."/></StackPanel></Border></Grid></Grid>
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14" Margin="0,12,0,0"><Grid>
            <StackPanel VerticalAlignment="Center" Margin="0,0,230,0"><TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="CORREÇÃO DO CLIMA"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="13" Text="Evita que o clima fique preso depois de missões e de carregar o save. Experimental: se o clima ficar estranho, desligue. Vale na próxima vez que abrir o jogo."/></StackPanel>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center"><RadioButton x:Name="ClimaOff" GroupName="Clima" Style="{StaticResource Switch}"><TextBlock Text="Desligado" FontSize="12" FontWeight="SemiBold"/></RadioButton><RadioButton x:Name="ClimaOn" GroupName="Clima" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligado" FontSize="12" FontWeight="SemiBold"/></RadioButton></StackPanel>
          </Grid></Border>
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14" Margin="0,12,0,0"><Grid>
            <StackPanel VerticalAlignment="Center" Margin="0,0,230,0"><TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="INTRODUÇÃO DO JOGO"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="13" Text="Mostra a abertura original quando o jogo inicia. Desligado, vai direto para a tela de início. Vale na próxima vez que abrir o jogo."/></StackPanel>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center"><RadioButton x:Name="IntroOff" GroupName="Intro" Style="{StaticResource Switch}"><TextBlock Text="Desligado" FontSize="12" FontWeight="SemiBold"/></RadioButton><RadioButton x:Name="IntroOn" GroupName="Intro" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligado" FontSize="12" FontWeight="SemiBold"/></RadioButton></StackPanel>
          </Grid></Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Conquistas -->
      <ScrollViewer x:Name="PageWins" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="38,0,16,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Conquistas" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/>
          <TextBlock Style="{StaticResource Hint}" Margin="0,0,0,14" FontSize="13" Text="As oficiais do jogo e as do StivenLVDK. Tudo fica guardado só no seu PC, sem ligação com a Xbox ou a PlayStation."/>
          <Border Style="{StaticResource Panel}" Padding="22,14"><Grid><Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
            <StackPanel><TextBlock Text="Tempo de jogo" Foreground="#D9A6C4" FontSize="12.5"/><TextBlock x:Name="WinTime" FontSize="24" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Foreground="#FF8AD2"/></StackPanel>
            <StackPanel Grid.Column="1"><TextBlock Text="Maior partida" Foreground="#D9A6C4" FontSize="12.5"/><TextBlock x:Name="WinBest" FontSize="24" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/></StackPanel>
            <StackPanel Grid.Column="2"><TextBlock Text="Partidas" Foreground="#D9A6C4" FontSize="12.5"/><TextBlock x:Name="WinRuns" FontSize="24" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/></StackPanel>
            <StackPanel Grid.Column="3"><TextBlock Text="Progresso no jogo" Foreground="#D9A6C4" FontSize="12.5"/><TextBlock x:Name="WinStory" FontSize="24" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/></StackPanel>
            <StackPanel Grid.Column="4"><TextBlock Text="Conquistas" Foreground="#D9A6C4" FontSize="12.5"/><TextBlock x:Name="WinCount" FontSize="24" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/></StackPanel>
          </Grid></Border>
          <StackPanel x:Name="WinList" Margin="0,6,0,10"/>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Jogo e saves -->
      <ScrollViewer x:Name="PageFiles" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="38,0,16,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Jogo e saves" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Margin="0,0,0,16"/>
          <!-- pasta do jogo -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="PASTA DO JOGO"/>
                <TextBlock x:Name="GameDirText" FontSize="13" Foreground="#F2F2F5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
              <Button x:Name="BtnGameDir" Grid.Column="1" Style="{StaticResource Btn}" Content="Trocar pasta" VerticalAlignment="Center" FontSize="12.5"/>
            </Grid>
          </Border>

          <!-- ETAPA 70: saves (abrir a pasta e importar de outra instalacao) -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="SAVES"/>
                <TextBlock x:Name="SaveText" FontSize="13" Foreground="#F2F2F5" TextWrapping="Wrap"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="12" Text="Importar traz o save de outra pasta do StivenLVDK, StivenLarp, Larp ou VODKA. O save atual vira backup antes."/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnSaveOpen" Style="{StaticResource Btn}" Content="Abrir pasta" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnSaveImport" Style="{StaticResource Btn}" FontSize="12.5"><TextBlock Text="Importar save" FontWeight="SemiBold" Foreground="#FF8AD2"/></Button>
              </StackPanel>
            </Grid>
          </Border>

          <Border Background="#0F060B" BorderBrush="#3A1A2C" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,0,0,6">
            <TextBlock Style="{StaticResource Hint}" Margin="0">
              <Run Text="Dicas:" Foreground="#FF8AD2" FontWeight="Bold"/>
              <Run Text=" o F10 dentro do jogo continua ajustando tudo na hora. Feche Discord e navegador para sobrar RAM. Se algo ficar estranho, use Restaurar padrão com o jogo fechado."/>
            </TextBlock>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14" Margin="0,8,0,0"><Grid>
            <StackPanel VerticalAlignment="Center" Margin="0,0,200,0"><TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="IDIOMA / LANGUAGE"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="13" Text="O idioma do launcher e de tudo o que é nosso dentro do jogo: F9, F10, Mod Menu, conquistas e pipelines. O launcher abre de novo ao trocar."/></StackPanel>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center"><RadioButton x:Name="LangPt" GroupName="lingua" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Português" FontSize="12" FontWeight="SemiBold"/></RadioButton><RadioButton x:Name="LangEn" GroupName="lingua" Style="{StaticResource Switch}"><TextBlock Text="English" FontSize="12" FontWeight="SemiBold"/></RadioButton></StackPanel>
          </Grid></Border>
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14" Margin="0,8,0,0"><Grid>
            <StackPanel VerticalAlignment="Center"><TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="ANIMAÇÕES DO LAUNCHER"/><TextBlock Style="{StaticResource Hint}" Margin="0" FontSize="13" Text="O sol, as luzes e a água da tela Jogar. Param sozinhas quando o launcher está minimizado e não mudam nada no jogo."/></StackPanel>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center"><RadioButton x:Name="AnimOn" GroupName="anim" Style="{StaticResource Switch}" IsChecked="True"><TextBlock Text="Ligadas" FontSize="12" FontWeight="SemiBold"/></RadioButton><RadioButton x:Name="AnimOff" GroupName="anim" Style="{StaticResource Switch}"><TextBlock Text="Desligadas" FontSize="12" FontWeight="SemiBold"/></RadioButton></StackPanel>
          </Grid></Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Graficos Avancados (ETAPA 44): as opcoes graficas do F10, montadas pelo codigo a partir de bin\graficos-avancados.txt -->
      <Grid x:Name="PageGraphics" Grid.Row="1" Margin="38,0,22,0" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0">
          <TextBlock Text="Gráficos Avançados" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,14" Text="As mesmas opções gráficas do F10, para ajustar antes de abrir o jogo. Cada mudança é salva na hora no settings.ini. Padrão do jogo: deixa o valor que o jogo usaria. Geração de quadros e multiplicador ficam na aba Jogar."/>
          <WrapPanel x:Name="GraphicsTabs" Margin="0,0,0,8"/>
        </StackPanel>
        <ScrollViewer x:Name="GraphicsScroll" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="0,0,0,10">
          <StackPanel x:Name="GraphicsList"/>
        </ScrollViewer>
      </Grid>

      <!-- pagina Sobre -->
      <ScrollViewer x:Name="PageGuide" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="38,0,16,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Orientações" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que ajuda o jogo a rodar liso e sem travadas na nossa build."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="1. ARQUIVO DE PAGINAÇÃO NO DISCO LOCAL C: (O MAIS IMPORTANTE)"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="O jogo usa muita memória. Quando a RAM enche, o Windows usa o arquivo de paginação no lugar dela. Se ele estiver num HD comum ou em outro disco, o jogo congela e engasga."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Altamente recomendado: deixe o arquivo de paginação só no Disco Local C:, de preferência num SSD NVMe, o mesmo do jogo. Deixe uns 40 GB livres no C:."/>
              <TextBlock x:Name="GuidePagefile" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF8AD2" Margin="0,2,0,10" TextWrapping="Wrap"/>
              <TextBlock Style="{StaticResource Section}" Margin="0,4,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="2. JOGO E STIVENLVDK NUM SSD"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Deixe a pasta do jogo e a pasta do StivenLVDK num SSD, de preferência NVMe. Num HD comum, o jogo demora muito para carregar e engasga ao andar pela cidade."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="3. PRIMEIRA ABERTURA: ESPERE OS SHADERS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Na primeira vez, e depois de cada atualização, aparece &quot;Compilando pipelines&quot; no topo da tela. Deixe terminar: pode levar vários minutos. Nesse tempo o jogo fica mais lento e com engasgos, e isso é normal."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Depois disso, o jogo abre em poucos segundos. Não apague a pasta cache: é nela que ficam os shaders prontos."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="4. CACHE DE SHADERS DA NVIDIA"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="No Painel de Controle da NVIDIA, em Gerenciar as configurações em 3D, mude &quot;Tamanho do cache do sombreador&quot; para 10 GB ou Ilimitado. Com o padrão, o cache enche e o jogo volta a compilar."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="5. AGENDAMENTO DE GPU ACELERADO POR HARDWARE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue em Configurações do Windows &gt; Sistema &gt; Tela &gt; Gráficos &gt; Alterar configurações gráficas padrão. Reinicie o PC depois. O Frame Generation precisa dele ligado."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="6. DRIVER DE VÍDEO E PROGRAMAS ABERTOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Mantenha o driver da NVIDIA atualizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Com 16 GB de RAM, feche navegador, Discord com vídeo e outros programas pesados antes de jogar: sobra mais memória para o jogo."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="7. DENTRO DO JOGO"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F10 abre as configurações. Q/E (LB/RB no controle) trocam de aba, as setas mudam a opção na hora e M troca para o menu clássico."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F9 mostra o FPS. No segundo toque aparece o painel completo, e no terceiro o contador é desligado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Prefira o modo de exibição sem borda. Trocar o modo de exibição com a geração de quadros ligada pode congelar a tela por alguns segundos."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Para mexer no settings.ini à mão, feche o jogo antes."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="8. CONTROLE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue o controle antes de abrir o jogo. Com ele ligado, o jogo mostra os botões do controle e esconde o cursor do mouse."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Precisa de ajuda ou tem alguma dúvida? Entre no servidor do Discord. Meu usuário: "/><Run Text="stiven2801" Foreground="#FF8AD2" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerGuide" Style="{StaticResource Btn}" Content="Entrar no servidor" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscordGuide" Style="{StaticResource Btn}" Content="Copiar usuário" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <ScrollViewer x:Name="PageFixes" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="38,0,16,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Correções realizadas" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que foi corrigido e melhorado no StivenLVDK até agora, incluindo erros do VODKA e do Larp que a nossa build resolveu."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10" BorderBrush="#FF1FA2" Margin="0,0,0,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="NOVIDADES DA V4.0"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo NVIDIA novo, baseado no VODKA, com correções e recompilação adaptadas para o Núcleo LVDK."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos travadinhas no núcleo NVIDIA, e geração de quadros mais estável com o MFG Super Motion."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD: MVFG com a imagem mais limpa. A sombra dos carros não rasga mais em chão claro, e há menos imagem dupla em velocidade."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="GTX 16: luz nos interiores, que ficavam muito escuros sem o ray tracing, e menos uso de memória de vídeo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD: mais proteção contra travamentos nas placas RX 9000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="LVDK Mod Menu, a tecla F6: voar, ir a um ponto do mapa, mais de 270 veículos, dinheiro, vida infinita, polícia, clima, hora e trânsito. Começa desligado e é só para o modo história. Em RTX, GTX 16 e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o clima que ficava preso depois de missões e de carregar o save. Chuva corrigida no núcleo NVIDIA."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Conquistas: as 55 do jogo e mais 37 nossas, com troféu e som na tela, e a aba com o seu tempo de jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="A introdução original do jogo voltou, com uma chave para pular na aba Mods."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Launcher e jogo em português e inglês: F9, F10, Mod Menu, conquistas e pipelines. O idioma vem do Windows, e você troca na aba Jogo e saves."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Visual novo no launcher, no F9, no F10 e no aviso de compilação, nas cores da nossa logo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aba Teclas no F10: troque qualquer tecla do teclado e do mouse dentro do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mod Menu: o dinheiro entra na hora, na carteira e no BuckMe, mesmo com a carteira zerada, e o valor no canto da tela acompanha."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mod Menu: encher a vida não liga mais a vida infinita, e a proteção de quem voa acaba sozinha depois do pouso."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mod Menu: climas e veículos agora aparecem em listas, com todos à vista."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Sensibilidade do mouse no F10: muda na hora e fica salva."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Importar save corrigido: o save agora vai sempre para o lugar certo, mesmo que antes tenha sido colado na pasta errada."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Launcher com informações completas do programa, para o antivírus não confundir com ameaça."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Memória das texturas ajustada sozinha pela placa: 4, 6 e 8 GB usam menos memória de vídeo. De 10 GB para cima, nada muda."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O mod TrueKeys, que impedia o mouse de girar a câmera, é desligado ao abrir o jogo. Nada é apagado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Alt + Enter corrigido nos núcleos GTX 16 e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD: o FPS não fica mais preso num limite baixo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="A geração de quadros do F10 e a do launcher agora andam juntas, e o F10 só mostra o que funciona na sua placa."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Resoluções ultrawide (em teste)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F6 não solta mais o mouse sem querer, e o aviso de desempenho vem desligado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O launcher agora mostra qual arquivo falhou e o que fazer quando o Windows não deixa ler as configurações."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="DESEMPENHO E ESTABILIDADE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleos próprios: lvdknvidia, lvdkgtx e lvdkamd. São baseados no VODKA e no Larp e recompilados por nós, com código-fonte modificado, diferente do deles."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O launcher liga sozinho o ajuste do driver NVIDIA que evita quedas no meio do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O launcher voltou a abrir em PCs em que o Windows perdeu o caminho do PowerShell."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Se o arquivo de configurações sumir, o launcher cria de novo em vez de dar erro."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Os 3 últimos logs ficam guardados na pasta logs, para descobrir a causa de uma queda."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos engasgos durante o jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Correção oficial da NVIDIA para os blocos que apareciam nas sombras do sol."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos uso de memória RAM: acabou com os congelamentos em PCs com 16 GB."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Shaders compilados em 4 threads: a primeira abertura fica mais rápida."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Suporte a placas AMD: o launcher detecta a sua placa e abre o núcleo certo, lvdkamd nas AMD e lvdknvidia nas NVIDIA."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Abertura em uns 10 segundos depois da primeira vez."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mais pipelines preparados no carregamento, para reduzir travadas em cutscenes e áreas movimentadas. Quanto mais RAM livre, melhor."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidas a franja colorida na beira da água e geometrias inválidas no ray tracing."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidos os blocos brancos e rosa na fumaça das boates."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos travadas ao mirar, dar zoom e em tiroteios."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O menu inicial responde enquanto os pipelines compilam."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo LVDK para NVIDIA, baseado no VODKA, com o 6x, o português e o visual do StivenLVDK mantidos."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Sombras: correção para os blocos quadrados e o granulado perto de lâmpadas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Água: correção para os pontos coloridos e as franjas claras na beira, à noite."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Fumaça e partículas: correção para o pisca-pisca e as texturas trocadas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O jogo salva em segundo plano, para não travar a imagem enquanto grava."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Campo de visão em 1ª pessoa e tamanho do painel F9 ajustáveis no F10."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="GTX série 16 (1630, 1650 e 1660): núcleo próprio com correção de luz e sombras. Correção de EkaL (KittyX FPS)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso ao clicar em JOGAR com o RivaTuner aberto junto com o MFG Super Motion, que podia fechar o jogo na abertura."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a fumaça e as explosões vermelhas/laranja à noite e em lugares fechados."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o chuviscado que aparecia no DLSS Ray Reconstruction."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Novas resoluções 16:10 (1920x1200, 2560x1600 e outras)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Resolução até 4K fácil de escolher no launcher e também no F10, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS padrão em Balanceado: melhor equilíbrio entre imagem e FPS."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="MFG Super Motion: o DLSS Frame Generation liberado nas RTX 2000 e 3000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Geração de quadros liberada até 6x (o VODKA oficial vai até 4x)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Estilo &quot;Fluidez alta, imagem mais limpa&quot; (modelo completo) como padrão recomendado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS FG nativo para RTX 40 e 50, sem mods. Nas RTX 50, já vem marcado e vai até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="XeSS FG, o gerador da Intel, nas placas AMD (2x). O MVFG continua, até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Chave para desligar a geração de quadros direto no launcher, em NVIDIA e AMD."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O 6x não cai mais para 4x quando o Frame Generation é religado (depois de um Alt+Tab, por exemplo)."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="MENU F10 E PAINEL F9"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10, painel F9 e aviso de compilação traduzidos para português, com 25 opções que faltavam."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10 com visual novo (o do Larp): abas no topo e a explicação de cada opção ao lado. A tecla M volta para o menu clássico."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o travamento ao mexer nas opções do F10 com as setas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Setas mudam a opção na hora; LB/RB (ou Q/E) trocam de aba."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o jogo sem controle depois de fechar o F10 (precisava clicar para voltar a jogar)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O rodapé do F10 mostra os botões do controle quando ele está ligado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Painel F9 com o FPS da geração de quadros em destaque e o FPS base do jogo ao lado."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CONTROLE E MOUSE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Um analógico com drift leve não trava mais o controle nem troca os ícones da tela para o teclado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Com o controle ligado, os ícones do jogo ficam sempre os do controle."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Cursor do Windows escondido no jogo, no mapa e nos menus quando o controle está em uso."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="LAUNCHER"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Launcher próprio do StivenLVDK, em preto e rosa, com a escolha da pasta do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Gráficos Avançados: mais de 100 opções gráficas em abas por categoria, para ajustar fora do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso quando sai uma versão nova, e pacote de atualização para quem já tem a build."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Importar save acha sozinho os saves do Larp, do LarpCity e do VODKA, e faz backup do atual antes."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a confirmação do Importar save, que dizia 0 jogos salvos mesmo quando havia save."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso do Agendamento de GPU acelerado por hardware, sem o falso &quot;desligado&quot;."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="&quot;Restaurar padrão&quot; volta tudo ao padrão do StivenLVDK, inclusive o menu F10 novo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Título da janela do jogo com o nome StivenLVDK."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF1FA2" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD: F9, F10 e aviso de compilação com o mesmo visual preto e rosa da versão NVIDIA."/></Grid>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
<!-- >>> SO-NO-ZIP -->
      <ScrollViewer x:Name="PageSupport" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="38,0,30,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Margin="0,0,0,6"><Run Text="Apoie meu projeto"/><Run Text="  (opcional)" FontSize="17" FontWeight="Normal" Foreground="#BDA9B6"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="O StivenLVDK é gratuito para todos. Esta página é só para quem quiser dar uma força."/>
          <Border Style="{StaticResource Panel}" Padding="20,18,20,18">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Foreground="#FF1FA2" Text="MUITO OBRIGADO POR ESTAR AQUI!"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Text="Fico muito feliz que você esteja usando o StivenLVDK. Só de você jogar e me contar o que achou, já me ajuda bastante."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Eu cuido de tudo sozinho, no meu tempo livre e com muito carinho: a programação, os testes, a tradução, os vídeos e o suporte no servidor do Discord."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Para programar e recompilar a build, conto com ferramentas de inteligência artificial, que são pagas. Hoje esses gastos saem do meu bolso, e faço isso com gosto, porque amo este projeto e a franquia GTA fez parte da minha infância."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Se não puder contribuir, está tudo bem, de verdade! Um like no vídeo, um log enviado ou uma ajuda a quem está começando já significam muito para mim."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="20,18,20,18">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <Border Background="White" CornerRadius="8" Padding="5" VerticalAlignment="Top" Margin="0,0,24,0">
                <Image x:Name="PixImg" Width="200" Height="200" RenderOptions.BitmapScalingMode="HighQuality"/>
              </Border>
              <StackPanel Grid.Column="1" VerticalAlignment="Center">
                <TextBlock Style="{StaticResource Section}" Foreground="#FF1FA2" Text="SE QUISER ME INCENTIVAR A CONTINUAR"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Text="Se gostou do meu trabalho e quiser fazer um agrado, fique à vontade para usar o Pix ao lado, com o valor que preferir. Qualquer ajuda é recebida com muita gratidão e me anima a continuar melhorando o projeto. A build e o suporte são os mesmos para todo mundo."/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,12,0,0"><Run Text="Por segurança, confira o nome no app do banco: "/><Run Text="Stivenalisson Melo da Cunha" Foreground="#FF8AD2" FontWeight="Bold"/></TextBlock>
                <Button x:Name="BtnPix" Style="{StaticResource Btn}" Content="Copiar código Pix" HorizontalAlignment="Left" Margin="0,14,0,0"/>
              </StackPanel>
            </Grid>
          </Border>
          <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="2,2,0,0"><Run Text="Obrigado de coração por fazer parte disso! "/><Run Text="&#x2665;" Foreground="#FF1FA2"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" Margin="2,8,0,12" Text="Projeto de fã, sem ligação com a Rockstar Games. Fork baseado no VODKA e no Larp."/>
        </StackPanel>
      </ScrollViewer>
<!-- <<< SO-NO-ZIP -->
<!-- >>> SO-NO-ZIP -->
      <ScrollViewer x:Name="PageFriends" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="38,0,16,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Apoiadores Oficiais" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,0,0,18" Text="Estas pessoas contribuíram financeiramente para o StivenLVDK acontecer. Muito obrigado por acreditarem no projeto!"/>
          <UniformGrid Columns="2">
            <Border CornerRadius="12" BorderThickness="1.5" Padding="22,18,20,18" Margin="0,0,14,0" BorderBrush="#FF1FA2"><Border.Background><LinearGradientBrush EndPoint="1,1"><GradientStop Color="#3A0D28"/><GradientStop Color="#14080F" Offset="1"/></LinearGradientBrush></Border.Background>
              <StackPanel>
                <Border HorizontalAlignment="Left" CornerRadius="9" Background="#FF1FA2" Padding="10,3"><TextBlock Text="DESTAQUE ESPECIAL" FontSize="11" FontWeight="Bold" Foreground="White"/></Border>
                <TextBlock Text="Mirian Baracho" FontSize="22" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" TextWrapping="Wrap" Margin="0,12,0,0"/>
                <TextBlock Text="Esposa do StiveN" FontSize="13" FontWeight="SemiBold" Foreground="#FF8AD2" Margin="0,3,0,0"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Contribuiu financeiramente para o projeto acontecer e ajudou em todas as ferramentas de inteligência artificial usadas na criação do StivenLVDK."/>
              </StackPanel>
            </Border>
            <Border CornerRadius="12" BorderThickness="1.5" Padding="22,18,20,18" Margin="0,0,14,0" BorderBrush="#FF1FA2"><Border.Background><LinearGradientBrush EndPoint="1,1"><GradientStop Color="#3A0D28"/><GradientStop Color="#14080F" Offset="1"/></LinearGradientBrush></Border.Background>
              <StackPanel>
                <Border HorizontalAlignment="Left" CornerRadius="9" Background="#FF1FA2" Padding="10,3"><TextBlock Text="DESTAQUE ESPECIAL" FontSize="11" FontWeight="Bold" Foreground="White"/></Border>
                <TextBlock Text="Guilherme Rocha" FontSize="22" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" TextWrapping="Wrap" Margin="0,12,0,0"/>
                <TextBlock Text="Sleeen no Discord e na Steam" FontSize="13" FontWeight="SemiBold" Foreground="#FF8AD2" Margin="0,3,0,0"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="14" Margin="0,10,0,0" Text="Está no projeto desde o início. Fez mais de 90% dos testes no próprio PC, ajudou muito no desenvolvimento e contribuiu financeiramente."/>
              </StackPanel>
            </Border>
          </UniformGrid>
          <TextBlock Style="{StaticResource Section}" Foreground="#FF1FA2" Margin="2,22,0,10" Text="APOIADORES OFICIAIS"/>
          <UniformGrid Columns="3">
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Ueliton Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Diogo Renan"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="William Floriano"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Claudia Coser"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Joao Barros"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Isaac Faustinoni"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Arthur Alcântara"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Erica Lima"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Adalto Siqueira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Adrian Lima"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Alan Barbosa"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Andre Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Andrew Santos"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Aroldo Gomes"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Bernardo Garcia Neto"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Breno Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Bruno Santos"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Bruno Oliveira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Carlos Lopes"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Carlos Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Davi Santos"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Diego Nascimento"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Eduardo Dietrich"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Edvaldo Costa Filho"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Eduardo Carvalho"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Ernanez Villar"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Fellipe Machado"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Francisco Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Gabriel Oliveira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Gilbert Contin"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Gustavo Pereira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Gustavo Souza"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Hedgard Pereira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Henrique Sampaio"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Isaac Reis"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Jean Ribeiro"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Jean Roberti"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Jean Master"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Jhonatas Teixeira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="João Correa"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="johnny_8k"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Jonatas Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="K dos Santos Fideles"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Lucas Mendes"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Lucas Santos"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Luiz Rangel"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Luiz Weeltz"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Marcos Cabral"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Marcos Pires"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Mário Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Marlon Costa"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Matheus Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Otávio Sobreira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Pablo Santos"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Patrik Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Paulo Barbosa"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Pedro Ratzke"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Pedro Martins"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Pedro Fagundes"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Pierry Pereira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Rafael Policarpo"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Rafael Machado"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Railson Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Ralphe Almeida"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Raphael Santos"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Renee Gouveia"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Richarlyson Pereira"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Sérgio Melo"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Sidney Caldas"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Thiago Souza"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Tiago Rodrigues"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Victor Pires"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Vinicius Spironelli"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Wagner Silva"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Wesley Nascimento"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Wesley Almeida"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Wesley de Paula"/></TextBlock></Border>
            <Border Style="{StaticResource Panel}" Padding="16,14" Margin="0,0,14,12"><TextBlock FontSize="15" FontWeight="SemiBold" TextWrapping="Wrap" VerticalAlignment="Center"><Run Text="♥  " Foreground="#FF1FA2"/><Run Text="Willian Cruz"/></TextBlock></Border>
          </UniformGrid>
        </StackPanel>
      </ScrollViewer>
<!-- <<< SO-NO-ZIP -->
      <ScrollViewer x:Name="PageAbout" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="38,0,30,10" Visibility="Collapsed">
        <StackPanel>
          <TextBlock Text="Sobre e créditos" FontSize="32" FontWeight="Bold" FontFamily="Bahnschrift, Segoe UI" Margin="0,0,0,20"/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="O QUE É O STIVENLVDK"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Text="O StivenLVDK é uma build feita com as melhores features do Larp e do VODKA: tudo de melhor unido em uma coisa só, e otimizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,8,0,0" Text="Em português e inglês, com a geração de quadros (MFG Super Motion) liberada em até 6x para as placas de vídeo RTX das séries 2000 e 3000."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="QUEM FEZ"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Build feita por "/><Run Text="Stiven Melo" Foreground="#FF8AD2" FontWeight="Bold"/><Run Text=", um grande fã da franquia Grand Theft Auto desde 2006."/></TextBlock>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,6" Text="DÚVIDAS E AJUDA"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Precisa de ajuda ou tem alguma dúvida? Entre no servidor do Discord. Meu usuário: "/><Run Text="stiven2801" Foreground="#FF8AD2" FontWeight="Bold"/></TextBlock>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnServerAbout" Style="{StaticResource Btn}" Content="Entrar no servidor" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnDiscord" Style="{StaticResource Btn}" Content="Copiar usuário" FontSize="12.5"/>
              </StackPanel>
            </Grid>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CRÉDITOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="Larp (LarpCity), o projeto original e base das features, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/larpcity/larp" Foreground="#FF8AD2">github.com/larpcity/larp</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="larp-amd, por iceboerg00, GPL-3.0 (a base do lvdkamd, o nosso núcleo para AMD): "/><Hyperlink NavigateUri="https://github.com/iceboerg00/larp-amd" Foreground="#FF8AD2">github.com/iceboerg00/larp-amd</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="VODKA, por skuza, GPL-3.0 (a base do lvdknvidia e do lvdkgtx, os nossos núcleos para NVIDIA, com 6x e em português): "/><Hyperlink NavigateUri="https://github.com/skuza-oss/vodka" Foreground="#FF8AD2">github.com/skuza-oss/vodka</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="Correção de luz e sombras para GTX série 16: EkaL (KittyX FPS)."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="MFG Super Motion (dlssg_sm86), por sdli1995, MIT."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" TextWrapping="Wrap" Text="Parte do Mod Menu foi adaptada do PengVIn (GPL-3.0). Lista de veículos: ragetools/vi-data e VISE (MIT)."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" TextWrapping="Wrap" Text="Luz nos interiores da GTX 16: Larp-Fall (Fall3D2) e AURA (GPL-3.0)."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Text="NVIDIA Streamline e DLSS. Intel XeSS Frame Generation."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="STIVENLVDK NO GITHUB"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13"><Hyperlink NavigateUri="https://github.com/Stiven0101/StivenLVDK" Foreground="#FF8AD2">github.com/Stiven0101/StivenLVDK</Hyperlink></TextBlock>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>

      <!-- rodape -->
      <Border Grid.Row="2"><Border.Background><LinearGradientBrush EndPoint="0,1"><GradientStop Color="#00080307"/><GradientStop Color="#F0080307" Offset=".3"/></LinearGradientBrush></Border.Background></Border>
      <DockPanel Grid.Row="2" Margin="42,0,20,8">
        <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center"><Button x:Name="BtnServer" Style="{StaticResource LinkBtn}" Foreground="#FFFFFF" Margin="0,0,22,0" Content="Discord"/><Button x:Name="BtnFolder" Style="{StaticResource LinkBtn}" Foreground="#CDBAC6" Margin="0,0,22,0" Content="Abrir pasta"/><Button x:Name="BtnRestore" Style="{StaticResource LinkBtn}" Foreground="#CDBAC6" Margin="0,0,22,0" Content="Restaurar padrão"/></StackPanel>
        <TextBlock DockPanel.Dock="Right" VerticalAlignment="Center" FontSize="13" Foreground="#CDBAC6" Margin="0,0,40,0"><Run Text="F10" Foreground="#FF8AD2" FontWeight="Bold"/><Run Text=" gráficos no jogo        "/><Run Text="F9" Foreground="#FF8AD2" FontWeight="Bold"/><Run Text=" mostra o FPS"/></TextBlock>
        <TextBlock x:Name="Status" VerticalAlignment="Center" FontSize="13" Foreground="#CDBAC6" Text="Pronto para jogar." TextTrimming="CharacterEllipsis" ToolTip="{Binding Text, RelativeSource={RelativeSource Self}}"/>
      </DockPanel>
    </Grid>

    <!-- primeira vez: escolher a pasta do jogo -->
    <Border x:Name="Welcome" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F2080307" Visibility="Collapsed">
      <Border Background="#14080F" BorderBrush="#FF1FA2" BorderThickness="1" CornerRadius="14"
              Width="560" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="WelcomeLogo" Height="130" HorizontalAlignment="Center" Margin="-20,-6,-20,10" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="34" FontWeight="Black" HorizontalAlignment="Center">
            <Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Stiven" Foreground="#F2F2F5"/><Run Text="LVDK" Foreground="#FF1FA2"/>
          </TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,14,0,0"
                     Text="Para começar, escolha a pasta raiz do jogo: a pasta que tem o arquivo game_scarlett_master.exe."/>
          <TextBlock Style="{StaticResource Hint}" TextAlignment="Center" Margin="0,8,0,0"
                     Text="Isso só é pedido uma vez. Depois é só escolher como jogar e clicar em JOGAR."/>
          <Button x:Name="BtnWelcome" Style="{StaticResource Btn}" Margin="0,24,0,0" HorizontalAlignment="Center" FontSize="15">
            <TextBlock Text="Escolher pasta do jogo" FontWeight="SemiBold" Foreground="#FF8AD2"/>
          </Button>
          <TextBlock x:Name="WelcomeStatus" Style="{StaticResource Hint}" TextAlignment="Center" Foreground="#FF6B6B" Margin="0,12,0,0"/>
          <Button x:Name="BtnWelcomeClose" Style="{StaticResource Btn}" Margin="0,18,0,0" HorizontalAlignment="Center" Content="Fechar"/>
        </StackPanel>
      </Border>
    </Border>
    <!-- primeira vez: orientacao do arquivo de paginacao (ETAPA 66) -->
    <Border x:Name="Guide" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F2080307" Visibility="Collapsed">
      <Border Background="#14080F" BorderBrush="#FF1FA2" BorderThickness="1" CornerRadius="14" Width="640" Padding="32,26" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock FontSize="26" FontWeight="Black" HorizontalAlignment="Center"><Run Text="Antes de jogar" Foreground="#F2F2F5"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,10,0,14" TextWrapping="Wrap" Text="É altamente recomendado deixar o arquivo de paginação do Windows no Disco Local C:, de preferência num SSD NVMe, junto com o jogo. Sem isso o jogo pode congelar e engasgar quando a memória RAM enche."/>
          <TextBlock x:Name="GuidePagefilePop" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF8AD2" TextAlignment="Center" Margin="0,0,0,14" TextWrapping="Wrap"/>
          <Border Background="#0F060B" BorderBrush="#3A1A2C" BorderThickness="1" CornerRadius="8" Padding="16,12,16,8">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,20,0,0">
            <Button x:Name="BtnGuideAll" Style="{StaticResource Btn}" Margin="0,0,10,0" Content="Ver todas as orientações"/>
            <Button x:Name="BtnGuideOk" Style="{StaticResource Btn}"><TextBlock Text="Entendi" FontWeight="SemiBold" Foreground="#FF8AD2"/></Button>
          </StackPanel>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" TextAlignment="Center" Margin="0,12,0,0" Text="Esta janela só aparece uma vez. As orientações ficam na aba Orientações, no menu de cima."/>
        </StackPanel>
      </Border>
    </Border>

  </Grid>
</Window>
'@

# v4.0: idioma: o escolhido na aba Jogo e saves; sem escolha, o do Windows
. (Join-Path $bin 'idioma.ps1')
$idioma = Get-LvdkIdioma $state.idioma
Read-LvdkIdioma (Join-Path $bin 'idiomas') $idioma
if ($idioma -ne 'pt') { Convert-LvdkXaml $xaml }
$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
'ModeDlss','ModeNative','GenHint','PresetHint','ConHint','ModeMvfg','ModeXess','ModeFsr','PresetBox','PresetC','PresetA','MultPanel','MultHint','ConS','ConX','FgOn','FgOff','GenBox',
'BtnRestore','BtnFolder','BtnPlay','Status','UpdateBox','GameDirText','BtnGameDir','Welcome','BtnWelcome','WelcomeStatus' |
    ForEach-Object { $ui[$_] = $win.FindName($_) }
if ($idioma -ne 'pt') { Use-LvdkIdioma $win }   # e os que o codigo muda depois
if ($idioma -eq 'en') { $win.FindName('LangEn').IsChecked = $true }
# ETAPA 40: janela sem a moldura do Windows (como o launcher do VODKA): arrastar, minimizar, fechar e as paginas.
$win.FindName('TitleBar').Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {} })
$win.FindName('BtnMin').Add_Click({ $win.WindowState = 'Minimized' })
$win.FindName('BtnClose').Add_Click({ $win.Close() })
$win.FindName('BtnWelcomeClose').Add_Click({ $win.Close() })
$pages = @('PagePlay', 'PageWins', 'PageMods', 'PageFiles', 'PageGraphics', 'PageFixes', 'PageAbout', 'PageGuide')
function Show-Page([string]$name) {
    foreach ($p in $pages) { $win.FindName($p).Visibility = $(if ($p -eq $name) { 'Visible' } else { 'Collapsed' }) }
    $win.FindName('Shade').Visibility = $(if ($name -eq 'PagePlay') { 'Collapsed' } else { 'Visible' })   # escurece a cena e cobre o sol
    $win.FindName('BtnPlay').Visibility = $(if ($name -eq 'PagePlay') { 'Visible' } else { 'Hidden' })
}
$win.FindName('NavPlay').Add_Checked({ Show-Page 'PagePlay' })
$win.FindName('NavGraphics').Add_Checked({ Show-Page 'PageGraphics'; Update-GraphicsPage })
$win.FindName('NavMods').Add_Checked({ Show-Page 'PageMods' })
$win.FindName('NavWins').Add_Checked({ Show-Page 'PageWins' })
$win.FindName('NavFiles').Add_Checked({ Show-Page 'PageFiles' })
$win.FindName('NavFixes').Add_Checked({ Show-Page 'PageFixes' })
$win.FindName('NavAbout').Add_Checked({ Show-Page 'PageAbout' })
$win.FindName('NavGuide').Add_Checked({ Show-Page 'PageGuide' })

# logo e icone (bin\assets). Sem os arquivos, o launcher abre igual, so sem a imagem.
function Read-Image([string]$path) {
    if (-not (Test-Path $path)) { return $null }
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri]$path; $b.EndInit(); $b.Freeze(); $b
}
$modLogo = Read-Image (Join-Path $bin 'assets\modmenu.png')
if ($modLogo) { $win.FindName('ModLogo').Source = $modLogo }
$logoImg = Read-Image (Join-Path $bin 'assets\logo.png')
if ($logoImg) { $win.FindName('LogoImg').Source = $logoImg; $win.FindName('WelcomeLogo').Source = $logoImg }
# ETAPA 95: contato no Discord, nas abas Sobre e Orientacoes
foreach ($n in 'BtnDiscord', 'BtnDiscordGuide') {
    $win.FindName($n).Add_Click({
        try { [Windows.Clipboard]::SetText('stiven2801'); $this.Content = 'Copiado!' }
        catch { $this.Content = 'Tente de novo' }
    })
}
# ETAPA 98: convite permanente do servidor, no menu lateral e nas abas Sobre e Orientacoes
foreach ($n in 'BtnServer', 'BtnServerAbout', 'BtnServerGuide') { $win.FindName($n).Add_Click({ Start-Process $discordUrl }) }
# >>> SO-NO-ZIP
# ETAPA 93: Pix opcional, desde a ETAPA 106 na pagina propria. Some sozinho se faltar o pix.png. O QR (pix.png) e este codigo sao o mesmo "copia e cola", sem valor definido.
$pixCode = '00020126580014BR.GOV.BCB.PIX0136be065bcc-ba53-4dbd-8e98-c26238b31c295204000053039865802BR5925Stivenalisson Melo da Cun6009SAO PAULO621405102Dk4IIUepC6304391C'
$pixImg = Read-Image (Join-Path $bin 'assets\pix.png')
if ($pixImg) { $win.FindName('PixImg').Source = $pixImg; $win.FindName('NavSupport').Visibility = 'Visible' }
$pages += 'PageSupport', 'PageFriends'
$win.FindName('NavFriends').Add_Checked({ Show-Page 'PageFriends' })
$win.FindName('NavSupport').Add_Checked({ Show-Page 'PageSupport' })
$win.FindName('BtnPix').Add_Click({
    try { [Windows.Clipboard]::SetText($pixCode); $this.Content = 'Código copiado!' }
    catch { $this.Content = 'Não copiou, tente de novo' }
})
# <<< SO-NO-ZIP
$win.AddHandler([Windows.Documents.Hyperlink]::RequestNavigateEvent, [Windows.Navigation.RequestNavigateEventHandler]{ param($s, $e) Start-Process $e.Uri.AbsoluteUri; $e.Handled = $true })
$iconFile = Join-Path $bin 'assets\icon.ico'
if (Test-Path $iconFile) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile, 'None', 'OnLoad') } catch {} }

# --- pasta do jogo (game-dir.txt, o mesmo arquivo que o configure.cmd escreve) ---
$gameDirFile = Join-Path $here 'game-dir.txt'
$gameExe = 'game_scarlett_master.exe'
function Get-GameDir {
    if (-not (Test-Path $gameDirFile)) { return $null }
    $d = (Get-Content $gameDirFile -TotalCount 1 -Encoding UTF8).Trim()
    if ($d -and (Test-Path (Join-Path $d $gameExe))) { $d } else { $null }
}
function Show-GameDir {
    $d = Get-GameDir
    if ($d) {
        $ui.GameDirText.Text = $d; $ui.GameDirText.ToolTip = $d
        $ui.Welcome.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true
    } else {
        $ui.GameDirText.Text = 'nenhuma pasta escolhida'
        $ui.Welcome.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false
    }
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = T "Escolha a pasta raiz do jogo (a que tem o $gameExe)"
    $dlg.ShowNewFolderButton = $false
    $cur = Get-GameDir; if ($cur) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $pick = $dlg.SelectedPath
    if (Test-Path (Join-Path $pick $gameExe)) { return $pick }
    # aceita tambem a pasta logo acima, se so uma subpasta tiver o jogo
    $sub = @(Get-ChildItem $pick -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName $gameExe) })
    if ($sub.Count -eq 1) { return $sub[0].FullName }
    throw "Não achei o $gameExe em $pick. Escolha a pasta que tem esse arquivo."
}
function Invoke-GameDirPick([System.Windows.Controls.TextBlock]$msg) {
    try {
        $d = Select-GameDir
        if (-not $d) { return }
        $d = (Resolve-Path $d).Path
        Set-Content -Path $gameDirFile -Value $d -Encoding UTF8
        $msg.Text = ''; $ui.Status.Text = 'Pasta do jogo salva.'
        Show-GameDir
    } catch { $msg.Text = $_.Exception.Message }
}
$ui.BtnWelcome.Add_Click({ Invoke-GameDirPick $ui.WelcomeStatus })
$ui.BtnGameDir.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de trocar a pasta.'; return }
    Invoke-GameDirPick $ui.Status
})
$multButtons = @($ui.MultPanel.Children)
$animar = $state.anim -ne 'off' -and -not $env:STIVENLARP_LAUNCHER_SNAPSHOT

# placa de video: o DLSS FG nativo precisa de RTX 40/50; o MFG Super Motion, de NVIDIA (feito para RTX 20/30)
# ETAPA 81: o fabricante vem do codigo do hardware (bin\placa.ps1), o mesmo que o launch.ps1 usa
. (Join-Path $bin 'placa.ps1')
$gpuList = @(Get-GpuList)
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_GPU) {   # so para conferir o visual
    $gpuList = @($env:STIVENLARP_LAUNCHER_FAKE_GPU -split ' / ' | ForEach-Object { [pscustomobject]@{ Name = $_; Id = 'PCI\VEN_' + $(if ($_ -match 'NVIDIA') { '10DE' } elseif ($_ -match 'AMD|Radeon') { '1002' } else { '8086' }) } })
}
$gpuPick = Select-Gpu $gpuList
$gpu = @{
    Name   = $gpuPick.Name
    Nvidia = $gpuPick.Vendor -eq 'nvidia'
    Amd    = $gpuPick.Vendor -eq 'amd'
    Rtx50  = $gpuPick.Name -match 'GeForce RTX\s*50[5-9]0'   # ETAPA 89: so as GeForce (Quadro RTX 5000 e RTX 5000 Ada nao sao serie 50)
    Rtx40  = $gpuPick.Name -match 'RTX\s*40\d\d'
    Gtx    = $gpuPick.Vendor -eq 'nvidia' -and $gpuPick.Name -match '\bGTX\b'   # ETAPA 91: sem DLSS
}
if (-not ($gpu.Rtx40 -or $gpu.Rtx50)) {
    $ui.ModeNative.IsEnabled = $false
    $ui.ModeNative.Visibility = 'Collapsed'   # v4.0: so aparece em quem pode usar
}
# ETAPA 89: serie 50 -> o DLSS FG nativo vem primeiro, recomendado e marcado. Vai ate 6x com o driver 595.97 ou mais novo
# (DLSS 4.5). Com driver antigo o nucleo baixa sozinho para o que a placa aceitar (4x).
$gpu.Driver = 0
if ($gpu.Rtx50) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('NativeBadge').Visibility = 'Visible'
    $ui.GenBox.Children.Remove($ui.ModeNative); $ui.GenBox.Children.Insert(0, $ui.ModeNative)
    try {
        # "32.0.15.9597" -> 595.97
        $dv = [string](Get-CimInstance Win32_VideoController -ErrorAction Stop | Where-Object { $_.PNPDeviceID -like 'PCI\VEN_10DE*' } | Select-Object -First 1).DriverVersion
        if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_DRIVER) { $dv = $env:STIVENLARP_LAUNCHER_FAKE_DRIVER }   # so para conferir o visual
        $n = $dv -replace '\D', ''
        if ($n.Length -ge 5) { $gpu.Driver = [int]$n.Substring($n.Length - 5) }
    } catch { }
}
# ETAPA 91: GTX nao tem DLSS -> o FSR 3 FG (2x) vem recomendado e marcado. O Super Motion continua clicavel para quem quiser testar.
if ($gpu.Gtx) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('FsrBadge').Visibility = 'Visible'
    $win.FindName('GpuWarnTitle').Text = 'Placa GTX: sem suporte oficial'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O StivenLVDK é feito para RTX, e o DLSS não existe nas GTX. Para tentar, use o FSR 3 FG, Series S e 1280x720. Há relatos de FPS baixo, interiores muito escuros e, em algumas GTX, jogo quase sem imagem."
    # ETAPA 113: a serie 16 tem um nucleo proprio (o launch.ps1 escolhe)
    if ($gpu.Name -match '\bGTX\s*16\d\d' -and (Test-Path (Join-Path $bin 'lvdkgtx.exe')) -and (Test-Path (Join-Path $bin 'shader-replace-gtx16'))) {
        $win.FindName('GpuWarnTitle').Text = 'Placa GTX 16: núcleo próprio'
        $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O jogo abre com um núcleo próprio para a série 16, com a correção do EkaL (KittyX FPS) para as sombras pretas e os pixels coloridos. Ela desliga o ray tracing, que a placa não tem. Use o FSR 3 FG e o Series S."
    }
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
}
if (-not $gpu.Nvidia) {
    $ui.ModeDlss.IsEnabled = $false
    $ui.ModeDlss.ToolTip = "O MFG Super Motion usa o DLSS da NVIDIA. Sua placa: $($gpu.Name)."
}
# VT (vodka-rdna presets.rs:13-15, pcsetup/rdna.rs:108-134): com Adrenalin anterior ao 26.11.2, avisa.
# So avisa: o JOGAR continua liberado. STIVENLARP_LAUNCHER_FAKE_ADRENALIN forca uma versao para testar.
$adrenalin = if ($env:STIVENLARP_LAUNCHER_FAKE_ADRENALIN) { $env:STIVENLARP_LAUNCHER_FAKE_ADRENALIN }
    elseif ($gpu.Amd) { Get-AdrenalinVersion $gpu.Name } else { $null }
$driverWarn = if ($adrenalin) { Test-AdrenalinDriver $adrenalin } else { $null }
if ($driverWarn) { if ($win.FindName('DriverWarn')) { $win.FindName('DriverWarnText').Text = $driverWarn; $win.FindName('DriverWarn').Visibility = 'Visible' } else { Write-Host "AVISO: $driverWarn" -ForegroundColor Yellow; try { $ui.Status.Text = "AVISO: $driverWarn" } catch {} } }
# VT (vodka-rdna presets.rs:57-74; VODKA-RDNA-LAUNCHER.md item 2): modelo de VRAM "Trim to fit".
# O preset liberado e o maior cujo piso cabe no hardware: Medium pede 7 GiB de VRAM e 15 GiB de RAM,
# High 11 GiB, Ultra 15 GiB + 30 GiB. Com 8 GB de VRAM e 16 GB de RAM sobra o Medium -> Series S.
# (16 GB de RAM reporta ~15,8 GiB, por isso o piso e 15.)
function Get-VramTier([double]$vramGb, [double]$ramGb) {
    if ($vramGb -ge 15 -and $ramGb -ge 30) { return 'Ultra' }
    if ($vramGb -ge 11 -and $ramGb -ge 15) { return 'High' }
    if ($vramGb -ge 7 -and $ramGb -ge 15) { return 'Medium' }
    return 'Low'
}
$ramGb = 0
try { $ramGb = [math]::Round((Get-CimInstance Win32_ComputerSystem -Property TotalPhysicalMemory -ErrorAction Stop).TotalPhysicalMemory / 1GB, 1) } catch {}
$vramGb = if ($env:STIVENLARP_LAUNCHER_FAKE_VRAM) { [double]$env:STIVENLARP_LAUNCHER_FAKE_VRAM } else { Get-GpuVramGb $gpu.Name }
$hwTier = Get-VramTier $vramGb $ramGb
$hwConsole = if ($hwTier -in 'High', 'Ultra') { 'X' } else { 'S' }
# ETAPA 74: o VODKA so da suporte a NVIDIA. Se o Windows nao disser o nome da placa, nao avisa.
$gpuUnsupported = [bool]$gpu.Name -and -not $gpu.Nvidia -and -not $gpu.Amd
# ETAPA 80: placa AMD abre o nucleo do Larp (bin\larp-amd\larp.exe) em vez do VODKA. Geradores: MVFG (ate 6x) e FSR (2x).
if ($gpu.Amd) {
    # VT (P0-2 + perfil medido): na AMD o padrao e o perfil medido na RX 7600 (docs\PERFIL-RX7600-i3-9100F.md):
    # FSR de upscale com a GERACAO DE QUADROS DESLIGADA (a FG e o gatilho do device-hung 0x887A0006),
    # texturas 2 niveis abaixo e stream budget 2000 (gravados uma vez no settings.ini/options.ini mais abaixo).
    if (-not $state.amd_profile) { $state.mode = 'fsr'; $state.mult = '2x'; $state.fg = 'off'; $state.amd_profile = $true }
    # VT: primeira abertura usa o console que o modelo de VRAM libera (8 GB + 16 GB -> Medium/Series S);
    # depois vale sempre a escolha da pessoa, gravada no launcher.json.
    if (-not $stateSaved) { $state.console = $hwConsole; $ui.Status.Text = "VRAM: $vramGb GB e $ramGb GB de RAM -> preset $hwTier, Series $hwConsole." }
    if ($win.FindName('FgRecommendation')) { $win.FindName('FgRecommendation').Text = 'Recomendado: desligada' }
    # VT: nosso build de performance do nucleo AMD e opcional - se estiver no pacote, ele e usado; o larp.exe original fica.
    $larpPerf = Test-Path (Join-Path $bin 'larp-amd\larp-perf.exe')
    $win.FindName('GpuWarnTitle').Text = 'Placa AMD: o jogo abre com o núcleo do Larp (em teste)'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VODKA só funciona em NVIDIA, então o launcher usa o Larp, que tem suporte a AMD. Os saves são os mesmos. Algumas placas AMD ainda podem ter crashes." + $(if ($larpPerf) { ' Usando o núcleo de performance (larp-perf.exe).' } else { '' })
    $win.FindName('GpuWarnTitle').Text = 'Placa AMD: o jogo abre com o lvdkamd'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O launcher usa o lvdkamd, o nosso núcleo para AMD, baseado no larp-amd. Os saves são os mesmos."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
    foreach ($n in 'ModeDlss', 'PresetBox', 'ModeNative') { $win.FindName($n).Visibility = 'Collapsed' }
    $win.FindName('PresetCol').Width = '0'
    $ui.ModeMvfg.Visibility = 'Visible'
    if (Test-Path (Join-Path $bin 'larp-amd\xess\libxess_fg.dll')) { $ui.ModeXess.Visibility = 'Visible' }   # ETAPA 102: XeSS FG (Intel), no nucleo AMD 4.7.3
}
$semMesh = ($gpu.Nvidia -and $gpu.Name -match '\b(GTX?\s*(1[01][0-9]{2}|[4-9][0-9]{2})|MX\s*[1-4][0-9]{2})(M|MX|\b)') -or ($gpu.Amd -and $gpu.Name -match '\b(RX\s*5[3-7][0-9]{2}|RX\s*[45][0-9]{2}|VEGA|R[579]\s+(M)?[0-9]{3}|HD\s*[0-9]{4})')
if ($semMesh) {
    $win.FindName('GpuWarnTitle').Text = 'Sua placa não consegue abrir o jogo'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O jogo é desenhado com um recurso chamado mesh shader, que ela não tem. Não é defeito do seu PC, e mudar as opções não resolve. Placas que têm: RTX 20 ou mais nova, GTX 16 e RX 6000 ou mais nova."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
}
if ($gpuUnsupported) {
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O StivenLVDK é para NVIDIA RTX, GTX 16 e AMD RX 6000 ou mais nova. Em outras placas o jogo costuma fechar sozinho ao compilar os shaders, com qualquer gerador de quadros."
    $win.FindName('GpuWarn').Visibility = 'Visible'
}

$win.FindName('GpuLine').Text = $(if ($gpu.Name) { ($gpu.Name -replace '^NVIDIA (GeForce )?|^AMD (Radeon )?', '') } else { 'Placa de vídeo' })
function Get-Mode { if ($ui.ModeDlss.IsChecked) { 'dlss' } elseif ($ui.ModeNative.IsChecked) { 'native' } elseif ($ui.ModeFsr.IsChecked) { 'fsr' } elseif ($ui.ModeXess.IsChecked) { 'xess' } else { 'mvfg' } }
function Get-Mult { ($multButtons | Where-Object { $_.IsChecked } | Select-Object -First 1).Tag }

function Update-Ui {
    $mode = Get-Mode
    $ui.GenHint.Text = switch ($mode) {
        'native' { if ($gpu.Rtx50) { 'O Frame Generation da sua placa, sem mods. O melhor para a RTX 50.' } else { 'O Frame Generation da sua placa, sem mods. Só 2x na RTX 40.' } }
        'fsr'    { 'O gerador da AMD: imagem boa e leve, só em 2x.' }
        'xess'   { 'O gerador da Intel, só em 2x. Use se o MVFG ficar borrado.' }
        'mvfg'   { 'O gerador do Larp, para qualquer marca de placa.' }
        default  { if ($gpu.Gtx) { 'Precisa do DLSS, que a sua GTX não tem.' } else { 'A sensação de fluidez mais forte, para RTX 20, 30 e 40.' } }
    }
    $ui.PresetHint.Text = if ($ui.PresetA.IsChecked) { 'Menos borrões e ghosting. O movimento fica um pouco menos liso.' } else { 'Movimento mais liso, mas com mais borrões e ghosting (rastros).' }
    $ui.ConHint.Text = if ($ui.ConX.IsChecked) { 'Gráficos base mais altos, mais pesado.' } else { 'Mais leve, o recomendado.' }
    $ui.PresetBox.IsEnabled = ($mode -eq 'dlss')
    $ui.PresetBox.Opacity = if ($mode -eq 'dlss') { 1 } else { 0.4 }
    foreach ($b in $multButtons) {
        $only2x = ($mode -in 'fsr', 'xess') -or ($mode -eq 'native' -and -not $gpu.Rtx50)
        if ($gpu.Amd) { $win.FindName('Mult4Badge').Visibility = $(if ($only2x) { 'Collapsed' } else { 'Visible' }) }   # ETAPA 103: no XeSS e no FSR so existe 2x
        $b.IsEnabled = (-not $only2x -or $b.Tag -eq '2x')
        if ($only2x -and $b.Tag -eq '2x') { $b.IsChecked = $true }
        # 5x e 6x: MFG Super Motion, MVFG na AMD e, desde a ETAPA 89, o DLSS FG nativo da RTX 50
        if ($mode -ne 'dlss' -and -not ($gpu.Rtx50 -and $mode -eq 'native') -and -not ($gpu.Amd -and $mode -eq 'mvfg') -and ($b.Tag -eq '5x' -or $b.Tag -eq '6x')) {
            $b.IsEnabled = $false
            if ($b.IsChecked) { ($multButtons | Where-Object { $_.Tag -eq $(if ($only2x) { '2x' } else { '4x' }) }).IsChecked = $true }
        }
    }
    # ETAPA 104: desligada, o gerador e o multiplicador ficam guardados, so apagados
    $fgOn = -not $ui.FgOff.IsChecked
    $ui.GenBox.IsEnabled = $fgOn; $ui.MultPanel.IsEnabled = $fgOn
    if (-not $fgOn) { $ui.MultHint.Text = 'Desligada: só os quadros reais, com a menor latência.'; return }
    $ui.MultHint.Text = switch ($mode) {
        'fsr'  { 'O FSR só funciona em 2x.' }
        'xess' { 'O XeSS só vai a 2x na AMD. Para mais, use o MVFG.' }
        'native' { if ($gpu.Rtx50 -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { "5x e 6x pedem o driver 595.97 ou mais novo. O seu é o $([int][math]::Floor($gpu.Driver / 100)).$('{0:00}' -f ($gpu.Driver % 100))." } elseif ($gpu.Rtx50) { 'RTX 50: de 2x a 6x. Quanto menos, mais limpa a imagem gerada e menor a latência.' } else { 'RTX 40: o DLSS FG nativo gera 1 quadro por quadro (2x).' } }
        'dlss' { 'Quanto menos, mais limpa a imagem e menor a latência.' }
        default { 'Quanto menos, mais limpa a imagem e menor a latência.' }
    }
}

# v4.0: o gerador e o multiplicador trocados no F10 aparecem aqui tambem
try {
    $iniFg = @{}
    foreach ($l in @(Get-Content $settingsIni -ErrorAction Stop)) { if ($l -match '^\s*(frame_generator|frame_generation)\s*=\s*(\w+)') { $iniFg[$matches[1]] = $matches[2] } }
    $g = $iniFg.frame_generator; $m = $iniFg.frame_generation
    if ($state.ini_gen -and $g -ne $state.ini_gen) {
        if ($g -in 'fsr', 'xess', 'mvfg') { $state.mode = $g }
        elseif ($g -eq 'dlss' -and $state.mode -notin 'dlss', 'native') { $state.mode = $(if ($gpu.Rtx40 -or $gpu.Rtx50) { 'native' } else { 'dlss' }) }
    }
    if ($state.ini_mult -and $m -ne $state.ini_mult) {
        if ($m -eq 'off') { $state.fg = 'off' } elseif ($m -match '^[2-6]x$') { $state.fg = 'on'; $state.mult = $m }
    }
} catch { }

# estado inicial
# ETAPA 89: na serie 50 o padrao e o nativo. Quem ja tinha escolhido antes passa uma vez; depois vale a escolha da pessoa.
if ($gpu.Rtx50 -and -not $state.rtx50_native) { $state.mode = 'native'; $state.rtx50_native = $true }
# ETAPA 91: nas GTX, o FSR; tambem passa uma vez so
if ($gpu.Gtx -and -not $state.gtx_fsr) { $state.mode = 'fsr'; $state.gtx_fsr = $true }
switch ($state.mode) { 'mvfg' { $ui.ModeDlss.IsChecked = $true } 'fsr' { $ui.ModeFsr.IsChecked = $true } 'native' { $ui.ModeNative.IsChecked = $true } default { $ui.ModeDlss.IsChecked = $true } }
if (-not $ui.ModeNative.IsEnabled -and $ui.ModeNative.IsChecked) { $ui.ModeDlss.IsChecked = $true }
if (-not $ui.ModeDlss.IsEnabled -and $ui.ModeDlss.IsChecked) { if ($gpu.Amd) { $ui.ModeMvfg.IsChecked = $true } else { $ui.ModeFsr.IsChecked = $true } }
if ($state.mode -eq 'xess' -and $ui.ModeXess.Visibility -eq 'Visible') { $ui.ModeXess.IsChecked = $true }
if ($state.preset -eq 'A') { $ui.PresetA.IsChecked = $true } else { $ui.PresetC.IsChecked = $true }
if ($state.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
($multButtons | Where-Object { $_.Tag -eq $state.mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
if (-not (Get-Mult)) { $multButtons[2].IsChecked = $true }   # 4x, o recomendado
foreach ($r in @($ui.ModeDlss, $ui.ModeNative, $ui.ModeMvfg, $ui.ModeXess, $ui.ModeFsr, $ui.FgOn, $ui.FgOff, $ui.PresetA, $ui.PresetC, $ui.ConS, $ui.ConX)) { $r.Add_Checked({ Update-Ui }) }
if ($state.fg -eq 'off') { $ui.FgOff.IsChecked = $true }   # ETAPA 104
Update-Ui
Show-GameDir
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'mods') { $win.FindName('NavMods').IsChecked = $true }
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'wins') { $win.FindName('NavWins').IsChecked = $true }
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'files') { $win.FindName('NavFiles').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'fixes') { $win.FindName('NavFixes').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'about') { $win.FindName('NavAbout').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'guidefim') { $win.FindName('NavGuide').IsChecked = $true; $win.FindName('PageGuide').ScrollToEnd() }   # so para conferir o visual
# >>> SO-NO-ZIP
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'aviso') { $ui.UpdateBox.Tag = 'Nova versão v4.0 disponível!'; $ui.UpdateBox.Visibility = 'Visible'; $win.FindName('NavFriends').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'friends') { $win.FindName('NavFriends').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'pix') { $win.FindName('NavSupport').IsChecked = $true }   # so para conferir o visual
# <<< SO-NO-ZIP
if ($env:STIVENLARP_LAUNCHER_FORCE_WELCOME) { $ui.Welcome.Visibility = 'Visible' }   # so para conferir o visual

# ETAPA 66: orientacao do arquivo de paginacao. A janela so aparece na primeira vez; depois fica na aba Orientacoes.
function Get-PagefileText {
    try {
        $use = @(Get-CimInstance Win32_PageFileUsage -ErrorAction Stop | ForEach-Object { $_.Name.Substring(0, 2).ToUpper() } | Sort-Object -Unique)
        if ($use.Count -eq 0) { return 'No seu PC: o arquivo de paginação está desligado. Ligue no C: seguindo os passos abaixo.' }
        $drv = $use -join ', '
        if ($use.Count -eq 1 -and $use[0] -eq 'C:') { return 'No seu PC: o arquivo de paginação já está só no C:. Tudo certo.' }
        if ($use -contains 'C:') { return "No seu PC: o arquivo de paginação está em $drv. O ideal é deixar só no C:." }
        return "No seu PC: o arquivo de paginação está em $drv, fora do C:. Recomendado trocar seguindo os passos abaixo."
    } catch { return '' }
}
$pfText = Get-PagefileText
$win.FindName('GuidePagefile').Text = $pfText; $win.FindName('GuidePagefilePop').Text = $pfText

# VT (P2-14): prontidao de memoria (pagefile/commit e RAM livre) antes de jogar.
# Regra do aviso: commit limit abaixo de 40 GB ou pagefile configurado que nao esta ativo.
# Devolve o texto do aviso, ou $null quando esta tudo certo. So avisa: nunca bloqueia o JOGAR.
function Test-MemoryReady {
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $commitGb = [math]::Round($os.TotalVirtualMemorySize / 1MB, 1)   # KB -> GB (limite de commit)
        $freeRamGb = [math]::Round($os.FreePhysicalMemory / 1MB, 1)     # KB -> GB
        $pf = @(Get-CimInstance Win32_PageFileUsage -ErrorAction Stop)
        $pfMb = [int](($pf | Measure-Object AllocatedBaseSize -Sum).Sum)
        $cfg = @((Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management' -Name PagingFiles -ErrorAction SilentlyContinue).PagingFiles | Where-Object { $_ })
        $missing = ($cfg.Count -gt 0 -and $pf.Count -eq 0)
        if ($commitGb -ge 40 -and -not $missing) { return $null }
        $drives = @($pf | ForEach-Object { $_.Name.Substring(0, 2).ToUpper() } | Sort-Object -Unique) -join ', '
        $stateText = if ($missing) { "o arquivo de paginação configurado ($($cfg -join '; ')) não está ativo agora" }
                     elseif ($pf.Count -eq 0) { 'o arquivo de paginação está desligado' }
                     else { "paginação ativa ($pfMb MB em $drives)" }
        return "Commit limit em $commitGb GB (RAM livre: $freeRamGb GB) e $stateText. Com o jogo pesado, isso pode travar a abertura.`nIsso precisa de admin para ajustar: abra o PowerShell como administrador, rode o comando abaixo e reinicie o PC (ou use sysdm.cpl > Desempenho > Memória virtual).`nGet-CimInstance Win32_ComputerSystem | Set-CimInstance -Property @{ AutomaticManagedPagefile = `$true }"
    } catch { return $null }
}
$memWarn = Test-MemoryReady
if ($memWarn) { if ($win.FindName('MemoryWarn')) { $win.FindName('MemoryWarnText').Text = $memWarn; $win.FindName('MemoryWarn').Visibility = 'Visible' } else { Write-Host "AVISO: $memWarn" -ForegroundColor Yellow; try { $ui.Status.Text = "AVISO: $memWarn" } catch {} } }

$guide = $win.FindName('Guide')
if (-not $state.guide_seen) { $guide.Visibility = 'Visible' }
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) { $guide.Visibility = $(if ($env:STIVENLARP_LAUNCHER_FORCE_GUIDE) { 'Visible' } else { 'Collapsed' }) }   # so para conferir o visual
$hideGuide = {
    $guide.Visibility = 'Collapsed'
    if (-not $state.guide_seen) { $state.guide_seen = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {} }
}
$win.FindName('BtnGuideOk').Add_Click({ & $hideGuide })
$win.FindName('BtnGuideAll').Add_Click({ & $hideGuide; $win.FindName('NavGuide').IsChecked = $true })

if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'guide') { $win.FindName('NavGuide').IsChecked = $true }   # so para conferir o visual

# v4.0: sem o settings.ini o JOGAR parava com um erro em ingles (ReadAllText): recria a partir do padrao
function Restore-MissingSettings {
    if (Test-Path -LiteralPath $settingsIni) { return }
    $p = Join-Path $here 'padrao-stivenlarp'
    $dir = Split-Path $settingsIni
    New-Item -ItemType Directory -Force $dir | Out-Null
    Copy-Item -LiteralPath (Join-Path $p 'settings.ini') $settingsIni
    $menu = Join-Path $dir 'menu_style.ini'
    if (-not (Test-Path -LiteralPath $menu)) { Copy-Item -LiteralPath (Join-Path $p 'menu_style.ini') $menu }
}

# v4.0: ajuste do driver NVIDIA (shader heap). Sem ele o driver pode parar no meio do jogo (erro 0x887A0005).
# `nvprofile` do nucleo: 0 = ja ligado, 1 = falhou, 2 = precisa de administrador, 3 = nada a fazer. Vale por nome de arquivo.
function Invoke-NvProfile([string]$exe) {
    try {
        $p = Start-Process -FilePath $exe -ArgumentList 'nvprofile' -WorkingDirectory $bin -WindowStyle Hidden -PassThru
        $null = $p.Handle
        if (-not $p.WaitForExit(15000)) { $p.Kill(); return 1 }
        return $p.ExitCode
    } catch { return 1 }
}
function Set-DriverProfile([string]$exe) {
    if ((Invoke-NvProfile $exe) -ne 2) { return }
    if ([int]$state.nvprofile_no -ge 2) { return }   # disse nao duas vezes: nao pergunta mais
    $msg = "Falta um ajuste no driver da sua placa NVIDIA.`n`nSem ele, o jogo pode fechar sozinho depois de alguns minutos. O ajuste só vale para o StivenLVDK e não muda os seus gráficos.`n`nSe você clicar em Sim, o Windows vai pedir permissão de administrador. É só desta vez.`n`nSim: ligar o ajuste e jogar.`nNão: jogar sem ele."
    if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Information') -ne 'Yes') { $state.nvprofile_no = [int]$state.nvprofile_no + 1; return }
    try { Start-Process -FilePath $exe -ArgumentList 'nvprofile' -WorkingDirectory $bin -Verb RunAs -WindowStyle Hidden -Wait } catch { }   # recusou o aviso do Windows: o jogo abre assim mesmo
}

# v4.0: diz qual arquivo falhou; o motivo do Windows vem sem o "Excecao ao chamar..."
function New-FileError([string]$path, $err) {
    $e = $err.Exception; while ($e.InnerException) { $e = $e.InnerException }
    $x = New-Object IO.IOException "Não deu para abrir o arquivo $(Split-Path $path -Leaf)."
    $x.Data['arquivo'] = $path; $x.Data['motivo'] = $e.Message.Trim(); $x
}
function Show-FileError($err) {
    $e = $err.Exception; while ($e -and -not $e.Data['arquivo']) { $e = $e.InnerException }
    if (-not $e) { return $false }
    $ui.Status.Text = $e.Message
    $msg = "O Windows não deixou o launcher abrir um arquivo de configuração.`n`nArquivo: $($e.Data['arquivo'])`nMotivo: $($e.Data['motivo'])`n`nA pasta do jogo não tem a ver com isso. O que fazer:`n1. Se o StivenLVDK está em um HD externo, pendrive ou no OneDrive, passe a pasta para um disco interno, por exemplo C:\StivenLVDK.`n2. Reinicie o PC e tente de novo.`n3. Se continuar, extraia o arquivo completo de novo em uma pasta nova.`n`nSe precisar de ajuda, mande uma foto deste aviso no nosso Discord."
    if ($env:STIVENLVDK_TESTE_ERRO) { [IO.File]::WriteAllText($env:STIVENLVDK_TESTE_ERRO, (T $msg)) } else { [void][Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'OK', 'Error') }
    $true
}

function Set-IniValue([string]$path, [string]$key, [string]$value, [string]$sep) {
    try { $text = [IO.File]::ReadAllText($path) } catch { throw (New-FileError $path $_) }
    $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
    # VT (P0-4): chave ausente nao aborta mais o JOGAR - ela e acrescentada no fim.
    if (-not [regex]::IsMatch($text, $pattern)) {
        $text = $text.TrimEnd() + "`r`n$key$sep$value`r`n"
    } else {
        $text = [regex]::Replace($text, $pattern, "$key$sep$value")
    }
    # VT (P1): escrita atomica com backup - o INI nunca fica pela metade se algo cair no meio.
    Copy-Item -LiteralPath $path -Destination "$path.bak" -Force -ErrorAction SilentlyContinue
    $tmp = "$path.tmp"
    [IO.File]::WriteAllText($tmp, $text)
    Move-Item -LiteralPath $tmp -Destination $path -Force
}

function Test-GameOpen { [bool](Get-Process lvdknvidia, lvdkgtx, lvdkamd, vodka, vodka-gtx16, larp, larp-perf -ErrorAction SilentlyContinue) }

# --- ETAPA 44: pagina Graficos Avancados ---
# bin\graficos-avancados.txt: secao|chave|nome|valor1;valor2;...|descricao (tirado do codigo do VODKA).
# Grava no data\7952987A\settings.ini a chave da secao certa; a que nao existir e acrescentada no fim da secao.
$graphicsFile = Join-Path $bin 'graficos-avancados.txt'
$valueNames = @{ 'default' = 'padrão do jogo'; 'off' = 'desligado'; 'on' = 'ligado'; 'native' = 'nativo'; 'quality' = 'qualidade'
    'balanced' = 'equilibrado'; 'performance' = 'desempenho'; 'ultra performance' = 'ultra desempenho'; 'ultra quality' = 'ultra qualidade'
    'low' = 'baixo'; 'medium' = 'médio'; 'high' = 'alto'; 'ultra' = 'ultra'; 'full' = 'completo'; 'borderless' = 'sem bordas'
    'windowed' = 'janela'; '1 level down' = '1 nível abaixo'; '2 levels down' = '2 níveis abaixo'; 'dlss' = 'DLSS'; 'fsr' = 'FSR'
    'xess' = 'XeSS'; 'rcas' = 'RCAS'; 'cas' = 'CAS'; 'boost' = 'boost' }
# ETAPA 80: opcoes que so o VODKA tem (nao aparecem com placa AMD, que usa o Larp)
$vodkaOnly = 'aim_vignette', 'crowd_density', 'display_mode', 'draw_scale', 'ray_reconstruction', 'traffic_density', 'upscaler_sharpener'
function Get-ValueName([string]$v) { if ($valueNames.ContainsKey($v)) { $valueNames[$v] } else { $v } }

function Read-IniValues([string]$path) {
    $out = @{}; $sec = ''
    if (-not (Test-Path $path)) { return $out }
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if ($line -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $out["$sec|$($Matches[1])"] = $Matches[2] }
    }
    $out
}

function Set-IniKey([string]$path, [string]$section, [string]$key, [string]$value) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path $path) { [IO.File]::ReadAllLines($path) | ForEach-Object { $lines.Add($_) } }
    $sec = ''; $secEnd = -1; $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); if ($sec -eq $section) { $secEnd = $i }; continue }
        if ($sec -eq $section) {
            if ($lines[$i] -match ('^\s*' + [regex]::Escape($key) + '\s*=')) { $lines[$i] = "$key = $value"; $found = $true; break }
            if ($lines[$i].Trim()) { $secEnd = $i }
        }
    }
    if (-not $found) {
        if ($secEnd -lt 0) { $lines.Add(''); $lines.Add("[$section]"); $lines.Add(''); $lines.Add("$key = $value") }
        else { $lines.Insert($secEnd + 1, ''); $lines.Insert($secEnd + 2, "$key = $value") }
    }
    [IO.File]::WriteAllText($path, (($lines -join "`r`n") + "`r`n"))
}

# ETAPA 45: cada opcao numa categoria (a ordem da lista e a ordem na tela)
$graphicsCategories = @(
    @('video',  'VÍDEO E TELA',              'Resolução, janela, HDR e limite de FPS.', 'Vídeo e tela'),
    @('upscale','UPSCALE E NITIDEZ',         'DLSS/FSR, modo do upscaler, nitidez e anti-aliasing.', 'Upscale e nitidez'),
    @('perf',   'DESEMPENHO E LATÊNCIA',     'Reflex, memória de vídeo, distância de desenho e densidade.', 'Desempenho e latência'),
    @('camera', 'CÂMERA E EFEITOS DE TELA',  'Primeira pessoa, desfoques, vinhetas e lens flare.', 'Câmera e efeitos'),
    @('light',  'ILUMINAÇÃO',                'Iluminação global, volumétricos e oclusão.', 'Iluminação'),
    @('shadow', 'SOMBRAS',                   'Sombras do sol, das luzes e da vegetação.', 'Sombras'),
    @('rt',     'RAY TRACING',               'Sombras com ray tracing e a estrutura RT.', 'Ray tracing'),
    @('texture','TEXTURAS',                  'Qualidade e distância das texturas.', 'Texturas'),
    @('detail', 'DETALHES E DISTÂNCIA',      'Objetos, vegetação, veículos e superfícies.', 'Detalhes e distância'),
    @('water',  'REFLEXOS E ÁGUA',           'Espelhos, reflexos e a água.', 'Reflexos e água'),
    @('people', 'PERSONAGENS E PARTÍCULAS',  'Pelo, cabelo e partículas.', 'Personagens e partículas'),
    @('other',  'OUTROS',                    '', 'Outros')
)
function Get-GraphicsCategory([string]$k) {
    switch -regex ($k) {
        '^(resolution|display_mode|hdr|frame_rate|sync_interval|desired_fps|gamma)$' { return 'video' }
        '^(upscaler.*|neural_rendering.*|ray_reconstruction|scaling_mode|taa|sharpen_intensity|manual_mip_bias|map_msaa)$' { return 'upscale' }
        '^(reflex|texture_detail|draw_scale|crowd_density|traffic_density|async_compute_enabled|transfer_queues_enabled|vrs_enabled|graphics_quality_preset)$' { return 'perf' }
        '^(first_person|depth_of_field|vignette|aim_vignette|dark_edges|heat_haze|motion_blur.*|lens_flares.*)$' { return 'camera' }
        '^(rt_.*|bvh_quality)$' { return 'rt' }
        'shadow' { return 'shadow' }
        '^(global_illumination_quality|lighting_quality|volumetrics.*|subsurface_scatter_quality|alpha_transmission|timecycle_quality|ssro_sample_count)$' { return 'light' }
        '^(water_.*|mirror_quality|reflection_quality)$' { return 'water' }
        '^(texture_.*|tex_lod_.*|decoration_resolution_shift|max_tex_upgrades_per_frame|.*_max_texture_quality)$' { return 'texture' }
        '^(particle_quality|fur_display_quality|hair_.*)$' { return 'people' }
        '^(lod_scale|grass_lod|small_cull_threshold|tessellation|tree_.*|imposter_quality|vehicle_.*|pom_quality|decal_quality|deepsurface_quality|damage_models_enabled)$' { return 'detail' }
        default { return 'other' }
    }
}

$script:graphicsBuilt = $false
$script:graphicsTab = 'video'
function Update-GraphicsPage {
    # ETAPA 46: abas horizontais por categoria; a lista mostra so a aba escolhida
    $tabs = $win.FindName('GraphicsTabs')
    if (-not $script:graphicsBuilt) {
        $tabs.Children.Clear()
        foreach ($cat in $graphicsCategories) {
            if ($cat[0] -eq 'other') { continue }
            $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gtab'; Style = $win.FindResource('Pill'); Tag = $cat[0]; Margin = '0,0,8,8' }
            $rb.Content = New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[3]; FontWeight = 'SemiBold'; FontSize = 13 }
            if ($cat[0] -eq $script:graphicsTab) { $rb.IsChecked = $true }
            $rb.Add_Checked({ param($s, $e) $script:graphicsTab = $s.Tag; Update-GraphicsPage })
            $tabs.Children.Add($rb) | Out-Null
        }
        $script:graphicsBuilt = $true
    }
    $list = $win.FindName('GraphicsList'); $list.Children.Clear()
    $win.FindName('GraphicsScroll').ScrollToTop()
    if (-not (Test-Path $graphicsFile)) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = 'Falta o bin\graficos-avancados.txt.'; Foreground = '#FF6B6B' })) | Out-Null; return }
    $values = Read-IniValues $settingsIni
    $cat = $graphicsCategories | Where-Object { $_[0] -eq $script:graphicsTab } | Select-Object -First 1
    if ($cat -and $cat[2]) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[2]; FontSize = 12; Foreground = '#A08A98'; Margin = '2,0,0,10' })) | Out-Null }
    foreach ($row in [IO.File]::ReadAllLines($graphicsFile, [Text.Encoding]::UTF8)) {
        $f = $row -split '\|', 5; if ($f.Count -lt 5) { continue }
        if ((Get-GraphicsCategory $f[1]) -ne $script:graphicsTab) { continue }
        $sec, $key, $label, $choiceText, $about = $f
        if ($LvdkGraficos[$key]) { $null, $label, $about = $LvdkGraficos[$key] }   # v4.0: em ingles
        if ($gpu.Amd -and $key -in $vodkaOnly) { continue }
        if ($key -like 'neural_rendering*') {   # v4.0: DLSS 5, exclusivo das GeForce RTX 5000
            if (-not $gpu.Rtx50) { continue }
            if ($key -eq 'neural_rendering') {
                $temDll = Test-Path (Join-Path $bin 'dlss\nvngx_dlssnr.dll')
                $about += T $(if (-not $temDll) { ' Falta o arquivo nvngx_dlssnr.dll da NVIDIA na pasta bin\dlss: sem ele, fica desligado.' } elseif ($gpu.Driver -gt 0 -and $gpu.Driver -lt 61088) { ' Seu driver é antigo: precisa do 610.88 ou mais novo.' } else { '' })
            }
        }
        $opts = @('default') + @($choiceText -split ';' | Where-Object { $_ })
        if ($key -eq 'resolution' -and $gpu.Gtx) { $opts = @($opts | Where-Object { $_ -notin $ultrawide }) }   # v4.0: o nucleo das GTX 16 nao tem ultrawide
        $cur = $values["$sec|$key"]; if (-not $cur) { $cur = 'default' }
        if ($opts -notcontains $cur) { $opts += $cur }

        $card = New-Object Windows.Controls.Border -Property @{ Background = '#14080F'; BorderBrush = '#3A1A2C'; BorderThickness = 1; CornerRadius = 8; Padding = '14,10'; Margin = '0,0,0,6' }
        $g = New-Object Windows.Controls.Grid
        $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '*'
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = 'Auto'
        $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
        $txt = New-Object Windows.Controls.StackPanel -Property @{ Margin = '0,0,14,0' }
        $nameRow = New-Object Windows.Controls.WrapPanel
        $nameRow.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $label; FontSize = 14; FontWeight = 'SemiBold'; Foreground = '#F2F2F5'; Margin = '0,0,8,0' })) | Out-Null
        if ($sec -eq 'untested') {
            $tag = New-Object Windows.Controls.Border -Property @{ BorderBrush = '#7A1552'; BorderThickness = 1; CornerRadius = 4; Padding = '5,0'; VerticalAlignment = 'Center'; ToolTip = 'O jogo lê esta opção, mas o efeito dela neste port não foi confirmado.' }
            $tag.Child = New-Object Windows.Controls.TextBlock -Property @{ Text = 'NÃO TESTADO'; FontSize = 9.5; FontWeight = 'Bold'; Foreground = '#BDA9B6' }
            $nameRow.Children.Add($tag) | Out-Null
        }
        $txt.Children.Add($nameRow) | Out-Null
        $txt.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $about; FontSize = 12; Foreground = '#BDA9B6'; TextWrapping = 'Wrap'; Margin = '0,2,0,0' })) | Out-Null
        $g.Children.Add($txt) | Out-Null

        if ($key -eq 'resolution') {
            # ETAPA 100: todas as resolucoes a vista, cada uma num botao
            $sizes = New-Object Windows.Controls.WrapPanel -Property @{ Margin = '0,10,0,0' }
            $info = @{ Sec = $sec; Key = $key; Label = $label }
            foreach ($o in $opts) {
                $name = $sizeNames[$o]; if (-not $name) { $name = $o }
                $sub = $(if ($o -eq 'default') { 'do jogo' } elseif ($o -in $ultrawide) { 'ultrawide' } elseif ($name -eq $o) { 'personalizada' } else { $o })
                $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gres'; Style = $win.FindResource('Pill'); Tag = @($info, $o); Margin = '0,0,8,0'; MinWidth = 96 }
                $sp = New-Object Windows.Controls.StackPanel
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $name; FontWeight = 'SemiBold'; FontSize = 13; HorizontalAlignment = 'Center' })) | Out-Null
                $sp.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $sub; FontSize = 11; Foreground = '#BDA9B6'; HorizontalAlignment = 'Center' })) | Out-Null
                $rb.Content = $sp
                if ($o -eq $cur) { $rb.IsChecked = $true }
                $rb.Add_Checked({ param($s, $e) Set-GraphicsResolution $s.Tag[0] $s.Tag[1] })
                $sizes.Children.Add($rb) | Out-Null
            }
            $txt.Children.Add($sizes) | Out-Null
            $txt.Margin = '0'
            $card.Child = $g
            $list.Children.Add($card) | Out-Null
            continue
        }
        $pick = New-Object Windows.Controls.StackPanel -Property @{ Orientation = 'Horizontal'; VerticalAlignment = 'Center' }
        [Windows.Controls.Grid]::SetColumn($pick, 1)
        $prev = New-Object Windows.Controls.Button -Property @{ Content = '‹'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $val = New-Object Windows.Controls.TextBlock -Property @{ Width = 150; TextAlignment = 'Center'; VerticalAlignment = 'Center'; FontSize = 13; FontWeight = 'SemiBold' }
        $next = New-Object Windows.Controls.Button -Property @{ Content = '›'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $info = @{ Sec = $sec; Key = $key; Label = $label; Opts = $opts; Index = [array]::IndexOf($opts, $cur); Val = $val }
        $val.Text = Get-ValueName $cur
        $val.Foreground = $(if ($cur -eq 'default') { '#BDA9B6' } else { '#FF8AD2' })
        $prev.Tag = @($info, -1); $next.Tag = @($info, 1)
        foreach ($b in $prev, $next) { $b.Add_Click({ param($s, $e) Step-GraphicsValue $s.Tag[0] $s.Tag[1] }) }
        $pick.Children.Add($prev) | Out-Null; $pick.Children.Add($val) | Out-Null; $pick.Children.Add($next) | Out-Null
        $g.Children.Add($pick) | Out-Null
        $card.Child = $g
        $list.Children.Add($card) | Out-Null
    }
    if ($idioma -ne 'pt') { Use-LvdkIdioma $tabs; foreach ($c in @($tabs.Children) + @($list.Children)) { Use-LvdkIdioma $c } }
}

$ultrawide = '2560x1080', '3440x1440', '3840x1200', '3840x1600', '5120x1440'   # v4.0: iguais nos nucleos NVIDIA e AMD
# ETAPA 100
$sizeNames = @{ 'default' = 'Padrão'; '1280x720' = '720p'; '1664x936' = '936p'; '1920x1080' = '1080p'; '2560x1440' = '2K'; '3840x2160' = '4K' }
function Set-GraphicsResolution($info, [string]$v) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar a resolução aqui (ou use o F10 dentro do jogo).'; Update-GraphicsPage; return }
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $ui.Status.Text = "Salvo: $($info.Label) = $(if ($v -eq 'default') { 'padrão do jogo' } else { $v })"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Step-GraphicsValue($info, [int]$dir) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar os gráficos aqui (ou use o F10 dentro do jogo).'; return }
    $n = $info.Opts.Count
    $info.Index = ($info.Index + $dir + $n) % $n
    $v = $info.Opts[$info.Index]
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $info.Val.Text = Get-ValueName $v
        $info.Val.Foreground = $(if ($v -eq 'default') { '#BDA9B6' } else { '#FF8AD2' })
        $ui.Status.Text = "Salvo: $($info.Label) = $(Get-ValueName $v)"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Get-HagsState {
    # ETAPA 32: pergunta ao driver (D3DKMT, WDDM 2.7) se o Agendamento de GPU esta ligado de verdade.
    # So o registro (HwSchMode) dava falso "desligado" quando o valor nao existe (ligado por padrao no Windows 11).
    # 'on' | 'off' | 'reboot' (ligado nas configuracoes, falta reiniciar) | 'unknown'
    $reg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    $live = $null
    try {
        if (-not ('StivenHags' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StivenHags {
    [StructLayout(LayoutKind.Sequential)] struct ADAPTERINFO { public uint hAdapter; public uint LuidLow; public int LuidHigh; public uint NumOfSources; public int Precise; }
    [StructLayout(LayoutKind.Sequential)] struct ENUM2 { public uint NumAdapters; public IntPtr pAdapters; }
    [StructLayout(LayoutKind.Sequential)] struct QUERY { public uint hAdapter; public int Type; public IntPtr pData; public uint Size; }
    [StructLayout(LayoutKind.Sequential)] struct CLOSE { public uint hAdapter; }
    [DllImport("gdi32.dll")] static extern int D3DKMTEnumAdapters2(ref ENUM2 e);
    [DllImport("gdi32.dll")] static extern int D3DKMTQueryAdapterInfo(ref QUERY q);
    [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref CLOSE c);
    // -1: nenhum adaptador respondeu; 0: suportado e desligado; 1: ligado
    public static int Query() {
        ENUM2 e = new ENUM2();
        if (D3DKMTEnumAdapters2(ref e) != 0 || e.NumAdapters == 0) return -1;
        int sz = Marshal.SizeOf(typeof(ADAPTERINFO));
        e.pAdapters = Marshal.AllocHGlobal(sz * (int)e.NumAdapters);
        int result = -1;
        try {
            if (D3DKMTEnumAdapters2(ref e) != 0) return -1;
            IntPtr caps = Marshal.AllocHGlobal(4);
            try {
                for (int i = 0; i < e.NumAdapters; i++) {
                    ADAPTERINFO a = (ADAPTERINFO)Marshal.PtrToStructure(new IntPtr(e.pAdapters.ToInt64() + i * sz), typeof(ADAPTERINFO));
                    Marshal.WriteInt32(caps, 0);
                    QUERY q = new QUERY(); q.hAdapter = a.hAdapter; q.Type = 70; q.pData = caps; q.Size = 4;   // KMTQAITYPE_WDDM_2_7_CAPS
                    if (D3DKMTQueryAdapterInfo(ref q) == 0) {
                        int v = Marshal.ReadInt32(caps);
                        if ((v & 1) != 0) { if ((v & 2) != 0) result = 1; else if (result < 0) result = 0; }   // HwSchSupported, HwSchEnabled
                    }
                    CLOSE c = new CLOSE(); c.hAdapter = a.hAdapter; D3DKMTCloseAdapter(ref c);
                }
            } finally { Marshal.FreeHGlobal(caps); }
        } finally { Marshal.FreeHGlobal(e.pAdapters); }
        return result;
    }
}
'@
        }
        $live = [StivenHags]::Query()
    } catch { $live = $null }
    if ($env:STIVENLARP_LAUNCHER_FAKE_HAGS) { return $env:STIVENLARP_LAUNCHER_FAKE_HAGS }   # so para testar os avisos
    if ($live -eq 1) { return 'on' }
    if ($live -eq 0) { if ($reg -eq 2) { return 'reboot' } else { return 'off' } }
    # o driver nao respondeu: so o registro decide, e so 1 (desligado de proposito) conta como desligado
    if ($reg -eq 2) { return 'on' }
    if ($reg -eq 1) { return 'off' }
    return 'unknown'
}

# ETAPA 112: o RivaTuner (contador de FPS do MSI Afterburner) e o MFG Super Motion juntos fecham o jogo na abertura
# (RTSSHooks64.dll, logo depois de "MFG Unlocker: DLL loaded"; visto em dois PCs).
function Test-RivaTuner {
    if ($env:STIVENLARP_LAUNCHER_FAKE_RTSS) { return $env:STIVENLARP_LAUNCHER_FAKE_RTSS -eq 'on' }   # so para testar o aviso
    return [bool](Get-Process -Name 'RTSS', 'RTSSHooksLoader', 'RTSSHooksLoader64' -ErrorAction SilentlyContinue)
}

# VT (perfil medido): na AMD, alinha UMA vez o settings.ini/options.ini com o que foi medido na RX 7600
# (docs\PERFIL-RX7600-i3-9100F.md): FSR de upscale, texturas 2 niveis abaixo e stream budget 2000.
# So grava chave que ainda esta no padrao do jogo - escolha feita pelo usuario nunca e sobrescrita.
# Set-IniValue ja faz backup e escrita atomica preservando o resto do arquivo (o INI real usa LF);
# Set-IniKey (que reescreve o arquivo) so entra quando a chave nao existe. Chave duplicada fica intocada.
if ($gpu.Amd -and -not $state.amd_ini -and -not (Test-GameOpen) -and ((Test-Path $settingsIni) -or (Test-Path (Join-Path $here 'options.ini')))) {
    try {
        $applied = @()
        if (Test-Path $settingsIni) {
            $iniMap = Read-IniValues $settingsIni
            foreach ($kv in @(@('upscaler', 'fsr'), @('texture_detail', '2 levels down'))) {
                $cur = $iniMap["picture|$($kv[0])"]
                if ($cur -and $cur -ne 'default') { continue }
                $n = @(Select-String -Path $settingsIni -Pattern ('^\s*' + $kv[0] + '\s*=')).Count
                if ($n -eq 1) { Set-IniValue $settingsIni $kv[0] $kv[1] ' = ' }
                elseif ($n -eq 0) { Set-IniKey $settingsIni 'picture' $kv[0] $kv[1] }
                else { continue }
                $applied += $kv[0]
            }
        }
        $optionsIni = Join-Path $here 'options.ini'
        if (Test-Path $optionsIni) {
            $optMap = Read-IniValues $optionsIni
            if (-not $optMap.ContainsKey('|stream_budget') -or $optMap['|stream_budget'] -eq 'default') { Set-IniValue $optionsIni 'stream_budget' '2000' ' = '; $applied += 'stream_budget' }
        }
        $state.amd_ini = $true
        $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8
        $ui.Status.Text = if ($applied.Count) { "Perfil AMD medido aplicado: $($applied -join ', ')." } else { 'Perfil AMD medido: nada a aplicar (ajustes do usuário mantidos).' }
    } catch { $ui.Status.Text = "Perfil AMD: $($_.Exception.Message)" }
}

$ui.BtnPlay.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'O jogo já está aberto.'; return }
        $core = if ($gpu.Amd) { if ($larpPerf) { 'larp-amd\larp-perf.exe' } else { 'larp-amd\lvdkamd.exe' } } elseif ($gpu.Name -match '\bGTX\s*16\d\d' -and (Test-Path (Join-Path $bin 'lvdkgtx.exe')) -and (Test-Path (Join-Path $bin 'shader-replace-gtx16'))) { 'lvdkgtx.exe' } else { 'lvdknvidia.exe' }   # v4.0: nucleos com o nosso nome
        if (-not (Test-Path (Join-Path $bin $core))) {
            # ETAPA 26: codigo-fonte do GitHub no lugar do pacote da Release
            $url = 'https://github.com/Stiven0101/StivenLVDK/releases/latest'
            $msg = "Falta o bin\$core`: esta pasta é o código-fonte do StivenLVDK, não o pacote para jogar.`n`nBaixe o StivenLVDK-vX.Y.zip em Assets, na página de Releases, e use a pasta dele.`n`nAbrir a página de download agora?"
            if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $url }
            return
        }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        if ($semMesh) {
            $msg = "Sua placa ($($gpu.Name)) não tem mesh shader, e o jogo precisa dele para aparecer na tela. Ele deve fechar sozinho ou ficar com a tela preta.`n`nTentar abrir assim mesmo?"
            if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
        }
        if ($gpuUnsupported) {
            $msg = "Sua placa ($($gpu.Name)) não é suportada: o StivenLVDK é para NVIDIA RTX, GTX 16 e AMD RX 6000 ou mais nova, e o jogo deve fechar sozinho.`n`nTentar abrir assim mesmo?"
            if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
        }
        $mode = Get-Mode; $mult = Get-Mult; $fgOn = -not $ui.FgOff.IsChecked
        $chosenMode = $mode; $chosenMult = $mult   # o que fica guardado para a proxima vez
        # ETAPA 112: o Super Motion carrega mesmo com a geracao de quadros desligada, entao o aviso vale nos dois casos
        if ($mode -eq 'dlss' -and -not $gpu.Amd -and (Test-RivaTuner)) {
            $other = if ($gpu.Rtx40 -or $gpu.Rtx50) { 'native' } else { 'fsr' }
            $otherName = if ($other -eq 'native') { 'DLSS FG nativo' } else { 'FSR 3 FG' }
            $msg = "O RivaTuner (o contador de FPS que vem com o MSI Afterburner) está aberto.`n`nJunto com o MFG Super Motion, ele pode fechar o jogo logo na abertura.`n`nSim: jogar com o $otherName desta vez.`nNão: jogar assim mesmo.`nCancelar: voltar, para você fechar o RivaTuner e o MSI Afterburner.`n`nPara ver o FPS sem ele, use a tecla F9 dentro do jogo."
            $answer = [Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNoCancel', 'Warning')
            if ($answer -eq 'Yes') { $mode = $other; if (-not $gpu.Rtx50) { $mult = '2x' } }
            elseif ($answer -ne 'No') { return }
        }
        # ETAPA 27: o DLSS Frame Generation (MFG Super Motion e o nativo) exige o Agendamento de GPU do Windows
        if ($fgOn -and $mode -in 'dlss', 'native') {
            # ETAPA 32: estado real pelo driver; o registro sozinho dava falso "desligado"
            $hags = Get-HagsState
            if ($hags -eq 'off') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está desligado no Windows.`n`nSem ele a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nPara ligar: Configurações > Sistema > Vídeo > Gráficos, ative a opção e reinicie o PC.`n`nSim: abrir essas configurações agora.`nNão: jogar assim mesmo."
                if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Warning') -eq 'Yes') {
                    Start-Process 'ms-settings:display-advancedgraphics'
                    return
                }
            } elseif ($hags -eq 'reboot') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está ligado nas configurações, mas o Windows só aplica depois de reiniciar o PC.`n`nAté reiniciar, a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nSim: jogar assim mesmo.`nNão: voltar (reinicie o PC e abra de novo)."
                if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        $preset = if ($ui.PresetA.IsChecked) { 'A' } else { 'C' }
        $console = if ($ui.ConX.IsChecked) { 'X' } else { 'S' }

        Restore-MissingSettings
        $generator = if ($mode -eq 'native') { 'dlss' } else { $mode }
        Set-IniValue $settingsIni 'frame_generator' $generator ' = '
        Set-IniValue $settingsIni 'frame_generation' $(if ($fgOn) { $mult } else { 'off' }) ' = '
        if ($mode -eq 'dlss') { Set-IniValue $sm86Ini 'Preset' $preset '=' }
        if ($gpu.Nvidia) { Set-DriverProfile (Join-Path $bin $core) }
        $state.ini_gen = $generator; $state.ini_mult = $(if ($fgOn) { $mult } else { 'off' })   # v4.0: para notar o que mudou no F10
        $env:STIVENLVDK_FG_NATIVO = $(if ($gpu.Rtx50) { if ($gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { '4' } else { '6' } } elseif ($gpu.Rtx40) { '2' } else { '' })   # v4.0: o limite do DLSS nativo no F10
        $state.console = $console; $state.mode = $chosenMode; $state.mult = $chosenMult; $state.preset = $preset; $state.fg = $(if ($fgOn) { 'on' } else { 'off' })   # ETAPA 66: guarda junto o guide_seen
        $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8

        $args_ = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $bin 'launch.ps1')`"")
        if ($console -eq 'S') { $args_ += '-SeriesS' }
        $args_ += switch ($mode) { 'dlss' { '-Sm86' } 'native' { '-NativeFg' } default { '-Mvfg' } }
        if ($gpu.Amd) { $args_ += '-Larp' }
        # v4.0: Mod Menu so com o botao da aba Mods, e so depois de uma copia do save
        $env:STIVENLVDK_MODMENU = ''
        if ($win.FindName('ModOn').IsChecked) {
            try {
                if (Test-Path $saveRoot) {
                    $copias = Join-Path $here 'data\7952987A\saves-backup'
                    $bk = Join-Path $copias ((Get-Date -Format 'yyyy-MM-dd_HH-mm-ss') + '-modmenu')
                    New-Item -ItemType Directory -Force $bk | Out-Null
                    Copy-Item $saveRoot $bk -Recurse -Force -ErrorAction Stop
                    # guarda as 5 ultimas copias feitas aqui
                    Get-ChildItem $copias -Directory -Filter '*-modmenu' | Sort-Object Name -Descending | Select-Object -Skip 5 | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
                }
                $env:STIVENLVDK_MODMENU = '1'
            } catch {
                if ([Windows.MessageBox]::Show((T "Não deu para copiar o seu save: $($_.Exception.Message)`n`nAbrir o jogo sem o Mod Menu?"), 'StivenLVDK', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        if ($win.FindName('IntroOn').IsChecked) { $args_ += '-Intro' }   # v4.0: sem isto o jogo pula a abertura
        $args_ += '-SemJanela'   # v4.0: so o launcher e o jogo aparecem
        Start-Process (Join-Path $PSHOME 'powershell.exe') -ArgumentList $args_ -WorkingDirectory $here -WindowStyle Hidden
        # v4.0: o sol se poe e o launcher fecha; o jogo ja esta abrindo
        $ui.Status.Text = 'Abrindo o jogo...'
        if ($animar) {
            $ui.BtnPlay.IsHitTestVisible = $false
            $por = $win.FindResource('Por').Clone(); $por.Add_Completed({ $win.Close() }); $por.Begin($win)
        } else { $win.Close() }
    } catch { if (-not (Show-FileError $_)) { $ui.Status.Text = "Erro: $($_.Exception.Message)" } }
})

$ui.BtnRestore.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de restaurar.'; return }
    $p = Join-Path $here 'padrao-stivenlarp'
    # VT (P1): confirma antes de sobrescrever e guarda backup do atual.
    if ([Windows.MessageBox]::Show('Restaurar o padrão do StivenLVDK? As configurações atuais serão substituídas (um backup é guardado antes).', 'StivenLVDK', 'YesNo', 'Warning') -ne 'Yes') { return }
    try {
        New-Item -ItemType Directory -Force (Split-Path $settingsIni) | Out-Null
        Copy-Item $settingsIni "$settingsIni.bak-restore" -Force -ErrorAction SilentlyContinue
        Copy-Item (Join-Path $p 'settings.ini') $settingsIni -Force
        Copy-Item (Join-Path $p 'launch.ps1') (Join-Path $bin 'launch.ps1') -Force
        Copy-Item (Join-Path $p 'lvdknvidia.exe') (Join-Path $bin 'lvdknvidia.exe') -Force
        Copy-Item (Join-Path $p 'options.ini') (Join-Path $here 'options.ini') -Force
        Copy-Item (Join-Path $p 'menu_style.ini') (Join-Path (Split-Path $settingsIni) 'menu_style.ini') -Force   # F10 com o menu novo (ETAPA 51)
        $ui.Status.Text = 'Padrão do StivenLVDK restaurado.'
    } catch { $ui.Status.Text = "Erro ao restaurar: $($_.Exception.Message)" }
})

$ui.BtnFolder.Add_Click({ Start-Process explorer.exe $here })

# --- ETAPA 70: saves. O jogo guarda em data\7952987A\saves\<usuario>\<perfil>\ (SARCnnnn = jogos salvos).
$saveRoot = Join-Path $here 'data\7952987A\saves'
# v4.0: o unico lugar em que os nucleos leem o save. Um save colado em outra pasta aqui dentro nao aparece no jogo
$saveGame = Join-Path $saveRoot '0009000000000001\00000000-0000-0000-0000-00007952987a'
function Get-SaveProfiles([string]$root) {
    # perfis = pastas que tem SARC* ou Player* dentro (o perfil do jogo, ex.: 00000000-...-00007952987a)
    if (-not (Test-Path $root)) { return @() }
    # a propria pasta conta: a confirmacao da importacao recebe o perfil direto (antes dizia "0 jogos salvos")
    @(@(Get-Item -LiteralPath $root -Force) + @(Get-ChildItem $root -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue) | Where-Object {
        @(Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'SARC*' -or $_.Name -like 'Player~*' }).Count -gt 0 })
}
function Get-SaveSummary([string]$root) {
    $p = @(Get-SaveProfiles $root)
    if ($p.Count -eq 0) { return @{ Count = 0; Last = $null } }
    $slots = @($p | ForEach-Object { Get-ChildItem $_.FullName -Directory -Filter 'SARC*' -ErrorAction SilentlyContinue })
    $last = $slots | ForEach-Object { Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    @{ Count = $slots.Count; Last = $(if ($last) { $last.LastWriteTime } else { $null }) }
}
function Show-Saves {
    $s = Get-SaveSummary $saveGame
    $win.FindName('SaveText').Text = $(if ($s.Count -eq 0) { 'Nenhum jogo salvo ainda.' }
        else { '{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.' -f $s.Count, $s.Last })
}
function Find-SaveSource([string]$pick) {
    # aceita a pasta da outra instalacao, a data, a 7952987A, a saves ou o proprio perfil
    $cand = @(Get-SaveProfiles $pick)
    $mine = (Resolve-Path -LiteralPath $saveGame -ErrorAction SilentlyContinue).Path
    $cand = @($cand | Where-Object { -not ($mine -and $_.FullName.StartsWith($mine, [StringComparison]::OrdinalIgnoreCase)) } | Where-Object { $_.FullName -notmatch '\\saves-backup' })
    $cand | Sort-Object { (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } -Descending | Select-Object -First 1
}
function Find-KnownSaves {
    # ETAPA 76: onde o Larp, o LarpCity e o VODKA guardam o save em %LOCALAPPDATA% (os mesmos lugares que o VODKA
    # procura): larp\data e as pastas dos launchers, ate dois niveis abaixo. Do mais novo para o mais antigo.
    $dirs = @(Join-Path $env:LOCALAPPDATA 'larp\data')
    foreach ($d in @(Get-ChildItem $env:LOCALAPPDATA -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'larp|americas|gta|vodka' })) {
        $dirs += Join-Path $d.FullName 'data'
        foreach ($s in @(Get-ChildItem $d.FullName -Directory -Force -ErrorAction SilentlyContinue)) {
            $dirs += Join-Path $s.FullName 'data'
            foreach ($q in @(Get-ChildItem $s.FullName -Directory -Force -ErrorAction SilentlyContinue)) { $dirs += Join-Path $q.FullName 'data' }
        }
    }
    $found = @()
    foreach ($d in @($dirs | Sort-Object -Unique)) {
        $saves = Join-Path $d '7952987A\saves'
        if (-not (Test-Path -LiteralPath $saves)) { continue }
        $p = Find-SaveSource $saves
        if (-not $p) { continue }
        $s = Get-SaveSummary $p.Parent.FullName
        if ($s.Count -gt 0) { $found += [pscustomobject]@{ Dir = $p; Count = $s.Count; Last = $s.Last } }
    }
    @($found | Sort-Object Last -Descending)
}
function Import-Save {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de importar o save.'; return }
    $src = $null
    $known = @(Find-KnownSaves)
    for ($i = 0; $i -lt $known.Count; $i++) {
        $k = $known[$i]
        $no = if ($i + 1 -lt $known.Count) { 'ver o próximo que achei' } else { 'escolher outra pasta' }
        $msg = "Achei um save do Larp/VODKA ({0} de {1}) em:`n{2}`n`n{3} jogo(s) salvo(s), o último em {4:dd/MM/yyyy HH:mm}.`n`nImportar este? (Não = {5})" -f ($i + 1), $known.Count, $k.Dir.FullName, $k.Count, $k.Last, $no
        $a = [Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNoCancel', 'Question')
        if ($a -eq 'Cancel') { return }
        if ($a -eq 'Yes') { $src = $k.Dir; break }
    }
    if (-not $src) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = T 'Escolha a pasta da outra instalação (StivenLVDK, StivenLarp, Larp ou VODKA) ou a pasta saves dela'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $src = Find-SaveSource $dlg.SelectedPath
        if (-not $src) { [void][Windows.MessageBox]::Show((T "Não achei nenhum save em:`n$($dlg.SelectedPath)`n`nEscolha a pasta da outra instalação: a que tem data\7952987A\saves."), 'StivenLVDK', 'OK', 'Warning'); return }
    }
    $s = Get-SaveSummary $src.FullName
    $msg = "Importar o save de:`n$($src.FullName)`n`n{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.`n`nO save atual será guardado em data\7952987A\saves-backup antes, e o importado entra no lugar dele." -f $s.Count, $s.Last
    if ([Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        # v4.0: sempre no lugar que o jogo le. A copia fica pronta ao lado antes de tirar o save atual do lugar
        $destPath = $saveGame
        $novo = Join-Path $here ('data\7952987A\save-importado-' + (Get-Date -Format 'yyyyMMddHHmmss'))
        New-Item -ItemType Directory -Force $novo | Out-Null
        Copy-Item (Join-Path $src.FullName '*') $novo -Recurse -Force -ErrorAction Stop
        if (Test-Path -LiteralPath $saveRoot) {
            $bk = Join-Path $here ('data\7952987A\saves-backup\' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
            New-Item -ItemType Directory -Force $bk | Out-Null
            Move-Item -LiteralPath $saveRoot $bk -ErrorAction Stop
        }
        New-Item -ItemType Directory -Force (Split-Path $destPath -Parent) | Out-Null
        Move-Item -LiteralPath $novo $destPath -ErrorAction Stop
        Show-Saves; $ui.Status.Text = 'Save importado. O anterior ficou em saves-backup.'
    } catch { [void][Windows.MessageBox]::Show((T "Não deu para importar: $($_.Exception.Message)`nO backup do save atual está em data\7952987A\saves-backup."), 'StivenLVDK', 'OK', 'Error') }
}
$win.FindName('BtnSaveOpen').Add_Click({
    New-Item -ItemType Directory -Force $saveRoot | Out-Null
    $p = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
    Start-Process explorer.exe $(if ($p) { $p.FullName } else { $saveRoot })
})
$win.FindName('BtnSaveImport').Add_Click({ Import-Save })
Show-Saves

# --- versao e aviso de versao nova (ETAPA 28) ---
$win.FindName('VerRun').Text = " v$appVersion"
function Test-Newer([string]$tag) { try { [version]($tag.Trim().TrimStart('v', 'V')) -gt [version]$appVersion } catch { $false } }
function Show-Update([string]$tag) {
    $ui.UpdateBox.Tag = "Nova versão $tag disponível!"

    $ui.UpdateBox.Visibility = 'Visible'
}
# v4.0: atualiza com um clique (bin\atualizar.ps1). Sem o arquivo de atualizacao ou o SHA-256 na Release, abre a pagina como antes
$script:updInfo = $null
$ui.UpdateBox.Add_Click({
    try {
        $u = $script:updInfo; $feito = Join-Path $bin 'atualizar.ps1'
        if (-not $u -or -not $u.url -or -not $u.sha -or -not (Test-Path -LiteralPath $feito)) { Start-Process $releasesUrl; return }
        if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de atualizar.'; return }
        $msg = "Atualizar o StivenLVDK para a $($u.tag) agora?`n`nSão $([math]::Ceiling($u.tam / 1MB)) MB. O launcher fecha, atualiza e abre de novo sozinho.`nSeus saves, configurações e shaders não são alterados.`n`nSim: atualizar agora.`nNão: ver as novidades no GitHub."
        $resp = [Windows.MessageBox]::Show((T $msg), 'StivenLVDK', 'YesNoCancel', 'Question')
        if ($resp -eq 'No') { Start-Process $releasesUrl; return }
        if ($resp -ne 'Yes') { return }
        $tmp = Join-Path ([IO.Path]::GetTempPath()) 'StivenLVDK-atualizar.ps1'
        Copy-Item -LiteralPath $feito $tmp -Force
        $a = @('-NoProfile', '-STA', '-ExecutionPolicy', 'Bypass', '-File', "`"$tmp`"", '-Raiz', "`"$here`"", '-Tag', $u.tag, '-Url', $u.url, '-Sha256', $u.sha, '-Tamanho', $u.tam)
        Start-Process (Join-Path $PSHOME 'powershell.exe') -ArgumentList $a -WindowStyle Hidden
        $win.Close()
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})
if ($env:STIVENLARP_LAUNCHER_FAKE_LATEST) {
    # so para teste: finge que esta e a ultima versao no GitHub
    if (Test-Newer $env:STIVENLARP_LAUNCHER_FAKE_LATEST) { Show-Update $env:STIVENLARP_LAUNCHER_FAKE_LATEST }
} elseif (-not $env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # pergunta ao GitHub a ultima Release sem travar a janela; sem internet, nao mostra nada
    $updPs = [powershell]::Create().AddScript({
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $rel = Invoke-RestMethod 'https://api.github.com/repos/Stiven0101/StivenLVDK/releases/latest' `
                -Headers @{ 'User-Agent' = 'StivenLVDK-Launcher' } -TimeoutSec 8
            $z = @($rel.assets | Where-Object { $_.name -eq "StivenLVDK-update-$($rel.tag_name).zip" })[0]
            $sha = if ("$($z.digest)" -match '^sha256:([0-9a-f]{64})$') { $Matches[1] }
            [pscustomobject]@{ tag = $rel.tag_name; url = $z.browser_download_url; sha = $sha; tam = [long]$z.size }
        } catch { $null }
    })
    $updAsync = $updPs.BeginInvoke()
    $updTimer = New-Object Windows.Threading.DispatcherTimer
    $updTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $updTimer.Add_Tick({
        if (-not $updAsync.IsCompleted) { return }
        $updTimer.Stop()
        try { $script:updInfo = @($updPs.EndInvoke($updAsync))[0]; $tag = $script:updInfo.tag; if ($tag -and (Test-Newer "$tag")) { Show-Update "$tag" } } catch {}
        $updPs.Dispose()
    })
    $updTimer.Start()
}


if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'graphics') { $win.FindName('NavGraphics').IsChecked = $true }   # so para conferir o visual
# v4.0: tempo de jogo e conquistas (bin\conquistas.ps1)
. (Join-Path $bin 'conquistas.ps1')
function New-WinCard($nome, $sobre, $falta, $tem) {
    $taca = [Windows.Media.Geometry]::Parse('M6,2 H18 V4 H22 V7 C22,10 20,12 17.3,12.4 C16.4,14.2 14.9,15.4 13,15.8 V18 H16 V21 H8 V18 H11 V15.8 C9.1,15.4 7.6,14.2 6.7,12.4 C4,12 2,10 2,7 V4 H6 Z M4,6 V7 C4,8.5 4.8,9.6 6.1,10.1 C6,9.6 6,9 6,8.5 V6 Z M20,6 H18 V8.5 C18,9 18,9.6 17.9,10.1 C19.2,9.6 20,8.5 20,7 Z')
    $card = New-Object Windows.Controls.Border -Property @{ Background = $(if ($tem) { '#2E0A20' } else { '#14080F' }); BorderBrush = $(if ($tem) { '#FF1FA2' } else { '#3A1A2C' }); BorderThickness = 1; CornerRadius = 10; Padding = '14,11'; Margin = '5' }
    $g = New-Object Windows.Controls.Grid
    $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = 'Auto'; $g.ColumnDefinitions.Add($c0)
    $g.ColumnDefinitions.Add((New-Object Windows.Controls.ColumnDefinition))
    $g.Children.Add((New-Object Windows.Shapes.Path -Property @{ Data = $taca; Fill = $(if ($tem) { '#FF1FA2' } else { '#5A4A54' }); Width = 34; Height = 32; Stretch = 'Uniform'; VerticalAlignment = 'Center'; Margin = '0,0,13,0' })) | Out-Null
    $t = New-Object Windows.Controls.StackPanel -Property @{ VerticalAlignment = 'Center' }; [Windows.Controls.Grid]::SetColumn($t, 1)
    $t.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $nome; FontSize = 14; FontWeight = 'SemiBold'; Foreground = $(if ($tem) { '#FFFFFF' } else { '#BDA9B6' }) })) | Out-Null
    $t.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $sobre; FontSize = 12; Foreground = '#BDA9B6'; TextWrapping = 'Wrap' })) | Out-Null
    $t.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $falta; FontSize = 11.5; Foreground = $(if ($tem) { '#FF8AD2' } else { '#A08A98' }); Margin = '0,3,0,0' })) | Out-Null
    $g.Children.Add($t) | Out-Null; $card.Child = $g
    $card
}
function New-WinGroup($titulo, $tem, $de) {
    $lista = $win.FindName('WinList')
    $lista.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = "$titulo  ·  $tem de $de"; FontSize = 12.5; FontWeight = 'Bold'; Foreground = '#FF8AD2'; Margin = '2,14,0,5' })) | Out-Null
    $box = New-Object Windows.Controls.Primitives.UniformGrid -Property @{ Columns = 3; Margin = '-5,0,-5,0' }
    $lista.Children.Add($box) | Out-Null
    , $box   # a virgula evita que o PowerShell desmonte a grade vazia
}
function Update-Wins {
    try { $d = Read-LvdkDados; $of = Read-LvdkOficiais } catch { $win.FindName('WinTime').Text = 'Arquivo com erro'; $win.FindName('WinTime').ToolTip = "Não deu para ler $LvdkDados"; return }
    $win.FindName('WinTime').Text = Format-LvdkTempo $d.segundos
    $win.FindName('WinBest').Text = Format-LvdkTempo $d.maior
    $win.FindName('WinRuns').Text = "$($d.vezes)"
    $hist = Get-LvdkProgresso; $win.FindName('WinStory').Text = $(if ($hist -ge 0) { '{0:0.##}%' -f $hist } else { '-' })
    $win.FindName('WinCount').Text = "$($d.ganhas.Count + $of.Count) de $($LvdkConquistas.Count + $LvdkOficiais.Count)"
    $win.FindName('TimeLine').Text = $(if ($d.segundos -ge 60) { "$(Format-LvdkTempo $d.segundos) de jogo" } else { '' })
    $win.FindName('WinList').Children.Clear(); $grupo = ''
    $box = New-WinGroup 'OFICIAIS DO JOGO' $of.Count $LvdkOficiais.Count
    foreach ($c in $LvdkOficiais) {
        $tem = $of.ContainsKey($c[0])
        if ($c[3] -and -not $tem) { $box.Children.Add((New-WinCard 'Conquista secreta' 'Faz parte da história. Aparece quando você liberar.' 'Bloqueada' $false)) | Out-Null }
        else { $box.Children.Add((New-WinCard $c[1] $c[2] $(if ($tem) { if ($of[$c[0]]) { "Liberada em $($of[$c[0]])" } else { 'Liberada (já estava no seu save)' } } elseif ($LvdkParciais[$c[0]]) { "$($LvdkParciais[$c[0]])% feito" } else { 'Bloqueada' }) $tem)) | Out-Null }
    }
    foreach ($c in $LvdkConquistas) {
        if ($c[5] -ne $grupo) {
            $grupo = $c[5]; $do = @($LvdkConquistas | Where-Object { $_[5] -eq $grupo })
            $box = New-WinGroup $grupo @($do | Where-Object { $d.ganhas.ContainsKey($_[0]) }).Count $do.Count
        }
        $quando = $d.ganhas[$c[0]]; $tem = [bool]$quando; $v = $d[$c[4]]
        $falta = if ($tem) { "Liberada em $quando" } elseif ($c[3] -le 1) { 'Bloqueada' } elseif ($c[4] -in 'segundos', 'maior') { "$(Format-LvdkTempo $v) de $(Format-LvdkTempo $c[3])" } else { "$v de $($c[3])" }
        $box.Children.Add((New-WinCard $c[1] $c[2] $falta $tem)) | Out-Null
    }
    if ($idioma -ne 'pt') { foreach ($c in @($win.FindName('WinList').Children)) { Use-LvdkIdioma $c } }
}
Update-Wins
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # so para conferir o visual: desenha a janela num PNG e sai, sem abrir nada
    $win.Show(); $win.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.ActualWidth), ([int]$win.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($win)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($env:STIVENLARP_LAUNCHER_SNAPSHOT); $enc.Save($fs); $fs.Close()
    $win.Close(); return
}
# v4.0: animacoes. Param com o launcher minimizado ou atras de outra janela. A chave fica na aba Jogo e saves e vale na hora
$agua = $win.FindResource('Agua').Clone(); $script:animando = $false
function Set-Agua([bool]$on) {
    if ($on -eq $script:animando) { return }
    if ($on) { $agua.Begin($win, $true) } else { $agua.Stop($win) }
    $script:animando = $on
}
if ($animar) { $win.Add_ContentRendered({ $win.FindResource('Nascer').Clone().Begin($win); Set-Agua $true }) }
$win.Add_Deactivated({ Set-Agua $false })
$win.Add_Activated({ Set-Agua $script:animar })
if ($state.anim -eq 'off') { $win.FindName('AnimOff').IsChecked = $true }
$saveAnim = { try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch { } }
# v4.0: aba Mods
$climaOff = Join-Path $bin 'sem-correcao-clima.txt'
if (Test-Path -LiteralPath $climaOff) { $win.FindName('ClimaOff').IsChecked = $true }
$win.FindName('ClimaOff').Add_Checked({ try { 'Correcao do clima desligada no launcher, aba Mods.' | Set-Content $climaOff -Encoding utf8 } catch { } })
$win.FindName('ClimaOn').Add_Checked({ Remove-Item -LiteralPath $climaOff -Force -ErrorAction SilentlyContinue })
if ($state.modmenu -eq 'on') { $win.FindName('ModOn').IsChecked = $true }
if ($state.intro -eq 'off') { $win.FindName('IntroOff').IsChecked = $true }
$win.FindName('IntroOn').Add_Checked({ $state.intro = 'on'; & $saveAnim })
$win.FindName('IntroOff').Add_Checked({ $state.intro = 'off'; & $saveAnim })
$win.FindName('ModOn').Add_Checked({ $state.modmenu = 'on'; & $saveAnim })
$win.FindName('ModOff').Add_Checked({ $state.modmenu = 'off'; & $saveAnim })
$trocaIdioma = { param($novo) $state.idioma = $novo; & $saveAnim; $exe = Join-Path $here 'StivenLVDK Launcher.exe'; if (Test-Path -LiteralPath $exe) { Start-Process $exe }; $win.Close() }
$win.FindName('LangPt').Add_Checked({ & $trocaIdioma 'pt' })
$win.FindName('LangEn').Add_Checked({ & $trocaIdioma 'en' })
$win.FindName('AnimOn').Add_Checked({ $script:animar = $true; $state.anim = 'on'; & $saveAnim; Set-Agua $true })
$win.FindName('AnimOff').Add_Checked({ $script:animar = $false; $state.anim = 'off'; & $saveAnim; Set-Agua $false })
$null = $win.ShowDialog()
