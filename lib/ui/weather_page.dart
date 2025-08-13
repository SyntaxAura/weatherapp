import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:weather_app/models/forecast_model.dart';
import 'package:weather_app/models/weather_model.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  WeatherModel? weatherModel;
  ForecastModel? forecastModel;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  // Асинхронная функция для получения данных о погоде
  getWeather(String city) async {
    final response = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$city&appid=b5df4031a40805aa77165664bd27c05e&units=metric',
      ),
    );

    if (response.statusCode == 200) {
      setState(() {
        weatherModel = WeatherModel.fromJson(jsonDecode(response.body));
      });
    }
  }

  getWeatherByPosition(Position position) async {
    final response = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=b5df4031a40805aa77165664bd27c05e&units=metric',
      ),
    );

    if (response.statusCode == 200) {
      setState(() {
        weatherModel = WeatherModel.fromJson(jsonDecode(response.body));
      });
    }
  }

  getForecast(String city) async {
    final response = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$city&appid=b5df4031a40805aa77165664bd27c05e&units=metric',
      ),
    );
    if (response.statusCode == 200) {
      setState(() {
        forecastModel = ForecastModel.fromJson(jsonDecode(response.body));
      });
    }
  }
  getForecastByPosition(Position position) async {
    final response = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?lat=${position.latitude}&lon=${position.longitude}&appid=b5df4031a40805aa77165664bd27c05e&units=metric',
      ),
    );
    if (response.statusCode == 200) {
      setState(() {
        forecastModel = ForecastModel.fromJson(jsonDecode(response.body));
      });
    }
  }

  // Вспомогательный виджет для отображения информации о погоде
  Widget _buildWeatherDetails() {
    // Если данные загружаются, показываем индикатор
    if (weatherModel == null) {
      return const Center(child: CircularProgressIndicator(color: Colors.blue));
    }

    // Извлекаем необходимые данные из модели
    final weather = weatherModel!.weather?.isNotEmpty == true
        ? weatherModel!.weather?.first
        : null;
    final main = weatherModel!.main;
    final wind = weatherModel!.wind;

    DateTime sunrise = DateTime.fromMillisecondsSinceEpoch(
      weatherModel!.sys!.sunrise! * 1000,
    );

    DateTime sunset = DateTime.fromMillisecondsSinceEpoch(
      weatherModel!.sys!.sunset! * 1000,
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Строка с датой/временем и городом
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat(
                  'MMMM EEEE yyyy, MM, dd hh:mm',
                ).format(DateTime.now()),
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              InkWell(
                onTap: showBottomSheetCity,
                child: Row(
                  children: [
                    Text(
                      weatherModel?.name ?? 'Нет данных',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          // Строка с основной информацией о погоде
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Иконка и описание погоды
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // const Icon(
                  //   Icons.wb_sunny_outlined,
                  //   size: 40,
                  //   color: Colors.grey,
                  // ),
                  Image.network(
                    'https://openweathermap.org/img/wn/${weather?.icon}@2x.png',
                    width: 40,
                    height: 40,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    weather?.main ?? 'Нет данных',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              // Температура
              Text(
                '${main?.temp?.round()}',
                style: const TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.w300,
                ),
              ),
              // Мин/макс температура
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${main?.tempMax?.round()}°C ↑',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${main?.tempMin?.round()}°C ↓',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),
          // Строка с детальной информацией
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDetailItem(
                // Иконка влажности
                icon: Icons.water_drop_outlined,
                value: '${main?.humidity}%',
                label: 'Humidity',
              ),
              _buildDetailItem(
                // Иконка давления
                icon: Icons.speed_outlined,
                value: '${main?.pressure}mBar',
                label: 'Pressure',
              ),
              _buildDetailItem(
                // Иконка ветра
                value: '${wind?.speed?.round()} km/h',
                label: 'Wind',
                icon: Icons.air_outlined,
              ),
            ],
          ),
          const SizedBox(height: 40),
          // Строка с детальной информацией
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDetailItem(
                // Иконка влажности
                icon: Icons.arrow_upward,
                value: DateFormat('HH:mm').format(sunrise),
                label: 'Sunrise',
              ),
              _buildDetailItem(
                // Иконка давления
                icon: Icons.arrow_downward,
                value: DateFormat('HH:mm').format(sunset),
                label: 'Sunset',
              ),
              _buildDetailItem(
                // Иконка ветра
                icon: Icons.sunny,
                value: '${sunset.difference(sunrise).inHours}',
                label: 'Daytime',
              ),
            ],
          ),
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: forecastModel?.list?.length ?? 0,
              itemBuilder: (context, index) {
                var item = forecastModel!.list![index];
                return Card(
                  child: Column(
                    children: [
                      SizedBox(width: 100),
                      Image.network(
                        'https://openweathermap.org/img/wn/${item.weather?.first.icon}@2x.png',
                        width: 40,
                        height: 40,
                      ),
                      Text(
                        DateFormat('dd HH').format(
                          DateTime.fromMillisecondsSinceEpoch(item.dt! * 1000),
                        ),
                      ),
                      Text('${item.main?.temp?.round()}'),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  showBottomSheetCity() async {
    TextEditingController controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('City'),
            TextField(controller: controller),
            ElevatedButton(
              onPressed: () {
                getWeather(controller.text);
                getForecast(controller.text);
                Navigator.pop(context);
              },
              child: Text('Search'),
            ),
            SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        );
      },
    );
  }

  void _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    var position = await Geolocator.getCurrentPosition();
    getWeatherByPosition(position);
    getForecastByPosition(position);
  }

  // Вспомогательный виджет для элементов деталей (иконка, значение, текст)
  Widget _buildDetailItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Colors.grey[600]),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[500])),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: double.infinity,
            width: double.infinity,
            alignment: Alignment.topCenter,
            child: Image.asset('assets/bg.png', fit: BoxFit.cover),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildWeatherDetails(),
          ),
        ],
      ),
    );
  }
}